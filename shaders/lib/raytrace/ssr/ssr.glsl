#ifndef LIB_RAYTRACE_SSR_SSR_GLSL
#define LIB_RAYTRACE_SSR_SSR_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/geometry/coordinates.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/raytrace/ssr/ssr_depth.glsl"

// Accepted-crossing tolerance in view-depth units: |ray - surface| <= SSR_TOL_SLOPE * travelled + SSR_TOL_BIAS.
#define SSR_TOL_SLOPE 0.1
#define SSR_TOL_BIAS 0.5

void MissSSRHit(out vec3 hit_screen, out bool hit_valid, out bool hit_sky) {
    hit_screen = vec3(0.0);
    hit_valid = false;
    hit_sky = false;
}

bool ScreenUVInside(vec2 uv) {
    // [0,1] comparisons already reject NaN (unordered) and +-Inf; no explicit IsFinite sweep needed.
    return all(greaterThanEqual(uv, vec2(0.0))) && all(lessThanEqual(uv, vec2(1.0)));
}

// One clip-space projection of origin and direction: moving a view-space
// distance t along the unit ray adds PROJ.xyz * t to the clip position and
// -t * dir.z to the clip w, so every screen-space crossing solves in closed form.
// Toward-eye rays leave through the near plane, all others through the far
// plane; crossings at or behind the origin fall back to a beyond-far sentinel.
// Screen-space chord: a straight (uv, NDC z) span from the origin to the
// projected exit. exit_on_far_plane is true when the clipped exit is the
// far-plane crossing, not a screen-edge exit; only away-from-eye rays reach
// it. Decided from the extent winner because the solved exit z/w straddles
// the plane within rounding.
void ComputeSSRChord(
        vec3 view_origin,
        vec3 view_dir,
        bool toward_eye,
        out vec3 chord_start_pos,
        out vec3 chord_span,
        out bool chord_exit_on_far_plane) {
    vec4 origin_clip = gbufferProjection * vec4(view_origin, 1.0);
    chord_start_pos = origin_clip.xyz / -view_origin.z * 0.5 + 0.5;
    vec4 direction_clip = gbufferProjection * vec4(view_dir, 0.0);

    // Iris 'far' is the render distance, not the clipping plane (~far * 4.0);
    // the fallback must exceed the oblique distance to the true far plane, or
    // chords stop short of it and their sky end never classifies.
    vec2 edge_near_t = ClipRayScreenCoordT(origin_clip, direction_clip, 1.0, u_clip_far_distance * 4.0);
    vec2 edge_far_t = ClipRayScreenCoordT(origin_clip, direction_clip, -1.0, u_clip_far_distance * 4.0);
    float trace_length = min(min(edge_near_t.x, edge_near_t.y), min(edge_far_t.x, edge_far_t.y));
    // The far exit is behind toward-eye rays; they cross the near boundary instead.
    float depth_plane = toward_eye ? -1.0 : 1.0;
    float depth_plane_t = (depth_plane * origin_clip.w - origin_clip.z) / (direction_clip.z - depth_plane * direction_clip.w);
    trace_length = min(trace_length, depth_plane_t);

    vec4 exit_clip = origin_clip + direction_clip * trace_length;
    chord_span = exit_clip.xyz / exit_clip.w * 0.5 + 0.5 - chord_start_pos;
    chord_exit_on_far_plane = !toward_eye && trace_length == depth_plane_t;
}

// Opaque rays bracket front-to-behind relative to the sampled surface,
// independent of their view-space z direction; initial occlusion is skipped
// until the ray becomes visible (no origin self-hit). Translucent rays keep
// their segment/thickness test and away-from-eye policy.
// The two march samples straddle the first accepted crossing; the un-prefixed
// position is the crossing end.
void MarchSSRChord(
        vec3 view_origin,
        vec3 chord_start_pos,
        vec3 chord_span,
        float jitter,
        int step_budget,
        bool opaque_trace,
        out vec3 bracket_previous_pos,
        out vec3 bracket_sample_pos,
        out float bracket_previous_ray_depth,
        out float bracket_previous_surface_sample,
        out float bracket_ray_depth,
        out float bracket_surface_sample,
        out bool bracket_hit_found) {
    vec3 march_step = chord_span / float(step_budget - 1);
    vec3 sample_pos = chord_start_pos + march_step * jitter;
    float ray_start_depth = -view_origin.z;
    bracket_previous_pos = chord_start_pos;
    bracket_previous_ray_depth = RayDepthFromScreen(chord_start_pos.z);
    bracket_previous_surface_sample = opaque_trace ? ReadDepthSample(chord_start_pos.xy) : 0.0;
    bool previous_behind = opaque_trace && DepthSampleBeforeRay(bracket_previous_surface_sample, bracket_previous_ray_depth);
    bracket_surface_sample = 0.0;
    bracket_ray_depth = bracket_previous_ray_depth;
    bracket_hit_found = false;

    for (int i = 0; i < step_budget; ++i) {
        if (!ScreenUVInside(sample_pos.xy)) break;

        bracket_surface_sample = ReadDepthSample(sample_pos.xy);
        bracket_ray_depth = RayDepthFromScreen(sample_pos.z);
        bool behind_surface = DepthSampleBeforeRay(bracket_surface_sample, bracket_ray_depth);
        bool depth_crossing = opaque_trace ? behind_surface && !previous_behind : behind_surface;
        if (depth_crossing) {
            // A coarse endpoint may sit far behind a sloping surface even when
            // the bracket contains an exact hit; validate opaque thickness at
            // the refined intersection instead.
            if (opaque_trace) {
                bracket_hit_found = true;
                break;
            }
            float surface_view_depth = bracket_surface_sample;
#if !defined(SSR_QUARTER_DEPTH_ACTIVE)
            surface_view_depth = LinearDepthFromScreenDepth(surface_view_depth);
#endif // !defined(SSR_QUARTER_DEPTH_ACTIVE)
            float segment_start_depth = LinearDepthFromScreenDepth(saturate(bracket_previous_pos.z));
            float segment_end_depth = LinearDepthFromScreenDepth(saturate(sample_pos.z));
            float hit_ray_depth = clamp(surface_view_depth,
                min(segment_start_depth, segment_end_depth),
                max(segment_start_depth, segment_end_depth));
            float travelled = max(hit_ray_depth - ray_start_depth, 0.0);
            if (abs(hit_ray_depth - surface_view_depth) <= SSR_TOL_SLOPE * travelled + SSR_TOL_BIAS) {
                bracket_hit_found = true;
                break;
            }
        }

        bracket_previous_pos = sample_pos;
        bracket_previous_ray_depth = bracket_ray_depth;
        bracket_previous_surface_sample = bracket_surface_sample;
        previous_behind = behind_surface;
        sample_pos += march_step;
    }
    bracket_sample_pos = sample_pos;
}

// Positive behind the surface in both depth encodings. Both are affine along
// the projected ray over a planar face, so a secant works inside the bracket
// without sampling unrelated UV depth (which fails on slopes).
float DepthResidual(float surface_sample, float ray_depth) {
#if defined(SSR_QUARTER_DEPTH_ACTIVE)
    return 1.0 / surface_sample - ray_depth;
#else
    return ray_depth - surface_sample;
#endif // defined(SSR_QUARTER_DEPTH_ACTIVE)
}

void RefineOpaqueSSR(
        vec3 bracket_previous_pos,
        vec3 bracket_sample_pos,
        float bracket_previous_ray_depth,
        float bracket_previous_surface_sample,
        float bracket_ray_depth,
        float bracket_surface_sample,
        float ray_start_depth,
        out vec3 hit_screen,
        out bool hit_valid,
        out bool hit_sky) {
    vec3 front_pos = bracket_previous_pos;
    vec3 behind_pos = bracket_sample_pos;
    float front_delta = DepthResidual(bracket_previous_surface_sample, bracket_previous_ray_depth);
    float behind_delta = DepthResidual(bracket_surface_sample, bracket_ray_depth);
    vec3 hit_pos;
#ifdef OPAQUE_SSR_BISECT
    for (int j = 0; j < OPAQUE_SSR_BISECT_STEPS; ++j) {
        vec3 mid_pos = 0.5 * (front_pos + behind_pos);
        float mid_delta = DepthResidual(ReadDepthSample(mid_pos.xy), RayDepthFromScreen(mid_pos.z));
        if (mid_delta > 0.0) {
            behind_pos = mid_pos;
            behind_delta = mid_delta;
        } else {
            front_pos = mid_pos;
            front_delta = mid_delta;
        }
    }
#endif // OPAQUE_SSR_BISECT
#ifdef SSR_INTERPOLATION
    float hit_fraction = saturate(-front_delta / max(behind_delta - front_delta, 1e-20));
    hit_pos = mix(front_pos, behind_pos, hit_fraction);
#else
    hit_pos = behind_pos;
#endif // SSR_INTERPOLATION
    float hit_surface = ReadDepthSample(hit_pos.xy);
    hit_sky = DepthSampleIsSky(hit_surface);
    if (hit_sky && hit_pos.z < 1.0) {
        MissSSRHit(hit_screen, hit_valid, hit_sky);
        return;
    }
    float surface_view_depth = hit_surface;
#if !defined(SSR_QUARTER_DEPTH_ACTIVE)
    surface_view_depth = LinearDepthFromScreenDepth(hit_surface);
#endif // !defined(SSR_QUARTER_DEPTH_ACTIVE)
    float hit_view_depth = LinearDepthFromScreenDepth(saturate(hit_pos.z));
    float travelled = abs(hit_view_depth - ray_start_depth);
    if (abs(hit_view_depth - surface_view_depth) > SSR_TOL_SLOPE * travelled + SSR_TOL_BIAS) {
        MissSSRHit(hit_screen, hit_valid, hit_sky);
        return;
    }

    hit_screen = vec3(hit_pos.xy, hit_sky ? 1.0 : hit_pos.z);
    hit_valid = true;
}

// Bisection localizes the depth flip inside the march bracket (planar faces and
// silhouette steps alike); off returns the raw crossing sample.
vec3 BisectSSRHit(vec3 previous_pos, vec3 sample_pos, bool toward_eye) {
#ifdef WATER_SSR_BISECT
    vec3 hit_pos = 0.5 * (previous_pos + sample_pos);
    // The initial step sign encodes the ray-depth direction, which reverses
    // for toward-eye rays.
    vec3 refine_step = (sample_pos - previous_pos) * (0.25 - 0.5 * float(toward_eye));
    for (int j = 0; j < WATER_SSR_BISECT_STEPS; ++j) {
        float mid_surface = ReadDepthSample(hit_pos.xy);
        float mid_ray_depth = RayDepthFromScreen(hit_pos.z);
#if defined(SSR_QUARTER_DEPTH_ACTIVE)
        float depth_delta = mid_ray_depth * mid_surface - 1.0;
#else
        float depth_delta = mid_surface - mid_ray_depth;
#endif // defined(SSR_QUARTER_DEPTH_ACTIVE)
        hit_pos += sign(depth_delta) * refine_step;
        refine_step *= 0.5;
    }
    return hit_pos;
#else
    return sample_pos;
#endif // WATER_SSR_BISECT
}

// The final chord-domain correction lands exactly on planar surfaces without
// clamping the jittered endpoint.
vec3 InterpolateSSRHit(vec3 previous_pos, vec3 sample_pos, vec3 hit_pos, float previous_ray_depth, float ray_depth) {
    float ray_depth_span = ray_depth - previous_ray_depth;
    float inverse_span = sign(ray_depth_span) / max(abs(ray_depth_span), 1e-20);
    // A zero span collapses hit_frac to the bracket's front sample; nonzero spans retain their sign.
    float hit_surface = ReadDepthSample(hit_pos.xy);
#if defined(SSR_QUARTER_DEPTH_ACTIVE)
    float hit_frac = saturate((1.0 / hit_surface - previous_ray_depth) * inverse_span);
#else
    float hit_frac = saturate((hit_surface - previous_ray_depth) * inverse_span);
#endif // defined(SSR_QUARTER_DEPTH_ACTIVE)
    return mix(previous_pos, sample_pos, hit_frac);
}

// Reported at the chord's projected far-plane exit rather than the jittered
// march endpoint, so the sky sample does not inherit the trace dither.
// The caller owns the far-plane decision.
void SkyEndpointHit(vec2 exit_uv, out vec3 hit_screen, out bool hit_valid, out bool hit_sky) {
    hit_screen = vec3(exit_uv, 1.0);
    hit_valid = true;
    hit_sky = true;
}

// A crossing that lands on sky keeps the far-plane endpoint and reports sky
// so consumers can suppress their glint term there.
void ClassifyScreenHit(vec3 screen_pos, out vec3 hit_screen, out bool hit_valid, out bool hit_sky) {
    hit_sky = DepthSampleIsSky(ReadDepthSample(screen_pos.xy));
    if (hit_sky && screen_pos.z < 1.0) {
        MissSSRHit(hit_screen, hit_valid, hit_sky);
        return;
    }
    hit_screen = vec3(screen_pos.xy, hit_sky ? 1.0 : screen_pos.z);
    hit_valid = true;
}

bool ResolveSSRMissOrSky(
        vec3 chord_start_pos,
        vec3 chord_span,
        bool chord_exit_on_far_plane,
        bool bracket_hit_found,
        float bracket_surface_sample,
        out vec3 hit_screen,
        out bool hit_valid,
        out bool hit_sky) {
    if (!bracket_hit_found || DepthSampleIsSky(bracket_surface_sample)) {
        if (chord_exit_on_far_plane) {
            vec2 exit_uv = chord_start_pos.xy + chord_span.xy;
            if (DepthSampleIsSky(ReadDepthSample(exit_uv))) {
                SkyEndpointHit(exit_uv, hit_screen, hit_valid, hit_sky);
                return true;
            }
        }
        if (!bracket_hit_found) {
            MissSSRHit(hit_screen, hit_valid, hit_sky);
            return true;
        }
    }
    return false;
}

// Opaque SSR (deferred3): reflected rays may point back toward the eye, so the
// chord can leave through the near plane; crossings use their actual depth bracket.
// March budget: OPAQUE_SSR_STEPS; bracket bisection: OPAQUE_SSR_BISECT with
// OPAQUE_SSR_BISECT_STEPS; final interpolation: the shared SSR_INTERPOLATION toggle.
void TraceOpaqueSSR(vec3 view_origin, vec3 view_dir, float jitter, out vec3 hit_screen, out bool hit_valid, out bool hit_sky) {
    bool toward_eye = view_dir.z > 0.0;
    vec3 chord_start_pos;
    vec3 chord_span;
    bool chord_exit_on_far_plane;
    ComputeSSRChord(view_origin, view_dir, toward_eye, chord_start_pos, chord_span, chord_exit_on_far_plane);
    vec3 bracket_previous_pos;
    vec3 bracket_sample_pos;
    float bracket_previous_ray_depth;
    float bracket_previous_surface_sample;
    float bracket_ray_depth;
    float bracket_surface_sample;
    bool bracket_hit_found;
    MarchSSRChord(
        view_origin,
        chord_start_pos,
        chord_span,
        jitter,
        OPAQUE_SSR_STEPS,
        true,
        bracket_previous_pos,
        bracket_sample_pos,
        bracket_previous_ray_depth,
        bracket_previous_surface_sample,
        bracket_ray_depth,
        bracket_surface_sample,
        bracket_hit_found);
    // The ray end is the chord's clipped exit unless a crossing was accepted; a
    // sky surface_sample at the final step is the ray passing the far plane, not
    // geometry. The exit pixel owns the sky decision (the last march sample rides
    // the trace jitter); edge exits are misses.
    if (ResolveSSRMissOrSky(chord_start_pos, chord_span, chord_exit_on_far_plane,
            bracket_hit_found, bracket_surface_sample, hit_screen, hit_valid, hit_sky)) {
        return;
    }

    RefineOpaqueSSR(
        bracket_previous_pos,
        bracket_sample_pos,
        bracket_previous_ray_depth,
        bracket_previous_surface_sample,
        bracket_ray_depth,
        bracket_surface_sample,
        -view_origin.z,
        hit_screen,
        hit_valid,
        hit_sky);
}

// Translucent SSR (water and glass gbuffers): reflections always travel away
// from the eye, so the chord exits through the far plane and only surfaces in
// front of the ray count as crossings.
// March budget: WATER_SSR_STEPS; bracket bisection: WATER_SSR_BISECT with
// WATER_SSR_BISECT_STEPS; final interpolation: the shared SSR_INTERPOLATION toggle.
void TraceTranslucentSSR(vec3 view_origin, vec3 view_dir, float jitter, out vec3 hit_screen, out bool hit_valid, out bool hit_sky) {
    vec3 chord_start_pos;
    vec3 chord_span;
    bool chord_exit_on_far_plane;
    ComputeSSRChord(view_origin, view_dir, false, chord_start_pos, chord_span, chord_exit_on_far_plane);
    vec3 bracket_previous_pos;
    vec3 bracket_sample_pos;
    float bracket_previous_ray_depth;
    float bracket_previous_surface_sample;
    float bracket_ray_depth;
    float bracket_surface_sample;
    bool bracket_hit_found;
    MarchSSRChord(
        view_origin,
        chord_start_pos,
        chord_span,
        jitter,
        WATER_SSR_STEPS,
        false,
        bracket_previous_pos,
        bracket_sample_pos,
        bracket_previous_ray_depth,
        bracket_previous_surface_sample,
        bracket_ray_depth,
        bracket_surface_sample,
        bracket_hit_found);
    if (ResolveSSRMissOrSky(chord_start_pos, chord_span, chord_exit_on_far_plane,
            bracket_hit_found, bracket_surface_sample, hit_screen, hit_valid, hit_sky)) {
        return;
    }

    vec3 hit_pos = BisectSSRHit(bracket_previous_pos, bracket_sample_pos, false);
#ifdef SSR_INTERPOLATION
    hit_pos = InterpolateSSRHit(bracket_previous_pos, bracket_sample_pos, hit_pos, bracket_previous_ray_depth, bracket_ray_depth);
#endif // SSR_INTERPOLATION
    ClassifyScreenHit(hit_pos, hit_screen, hit_valid, hit_sky);
}

#endif // LIB_RAYTRACE_SSR_SSR_GLSL
