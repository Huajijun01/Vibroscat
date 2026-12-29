#ifndef LIB_RAYTRACE_SSR_SSR_GLSL
#define LIB_RAYTRACE_SSR_SSR_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/geometry/coordinates.glsl"
#include "/lib/geometry/scene_depth.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/raytrace/ssr/ssr_depth.glsl"

// Accepted-crossing tolerance in view-depth units: |ray - surface| <= SSR_TOL_SLOPE * travelled + SSR_TOL_BIAS.
#define SSR_TOL_SLOPE 0.1
#define SSR_TOL_BIAS 0.5

#if defined(SSR_DEPTH_ACTIVE)
void MissSSRHit(out vec3 hit_screen, out bool hit_valid, out bool hit_sky) {
    hit_screen = vec3(0.0);
    hit_valid = false;
    hit_sky = false;
}
#endif // defined(SSR_DEPTH_ACTIVE)

bool ScreenUVInside(vec2 uv) {
    // [0,1] comparisons already reject NaN (unordered) and +-Inf; no explicit IsFinite sweep needed.
    return all(greaterThanEqual(uv, vec2(0.0))) && all(lessThanEqual(uv, vec2(1.0)));
}

#if defined(DISTANT_SCENE_ACTIVE)
// All SSR hits carry UV and reciprocal view depth, independent of the receiver.
vec3 SSRHitViewPosition(vec3 hit_screen) {
    return ViewFromNDCDepth(hit_screen.xy * 2.0 - 1.0, 1.0 / hit_screen.z, gbufferProjection);
}

// Keep previous view depth in metres for the opaque reflection footprint.
vec3 SSRHitToPrevious(vec3 hit_screen, bool apply_camera_delta) {
    vec3 world_pos = ViewToWorldSpace(SSRHitViewPosition(hit_screen));
    if (apply_camera_delta) world_pos += u_camera_delta;
    vec4 clip = gbufferPreviousProjection * (gbufferPreviousModelView * vec4(world_pos, 1.0));
    return vec3(clip.xy / clip.w * 0.5 + 0.5, clip.w);
}
#endif // defined(DISTANT_SCENE_ACTIVE)

#if defined(SSR_DEPTH_ACTIVE)
// One clip-space projection of origin and direction: moving a view-space
// distance t along the unit ray adds PROJ.xyz * t to the clip position and
// -t * dir.z to the clip w, so every screen-space crossing solves in closed form.
// Toward-eye rays leave through the near plane, all others through the far
// plane; crossings at or behind the origin fall back to a beyond-far sentinel.
// Screen-space chord: a straight (UV, ray depth) span from the origin to the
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
    mat4 projection = gbufferProjection;
    vec2 focal = vec2(projection[0][0], projection[1][1]);
    vec4 origin_clip = vec4(focal * view_origin.xy + projection[2].xy * view_origin.z,
        projection[2].z * view_origin.z + projection[3].z, -view_origin.z);
    chord_start_pos = origin_clip.xyz / -view_origin.z * 0.5 + 0.5;
    vec4 direction_clip = vec4(focal * view_dir.xy + projection[2].xy * view_dir.z,
        projection[2].z * view_dir.z, -view_dir.z);

    // Iris 'far' is the render distance, not the clipping plane (~far * 4.0);
    // the fallback must exceed the oblique distance to the true far plane, or
    // chords stop short of it and their sky end never classifies.
    vec2 edge_near_t = ClipRayScreenCoordT(origin_clip, direction_clip, 1.0, u_clip_far_distance * 4.0);
    vec2 edge_far_t = ClipRayScreenCoordT(origin_clip, direction_clip, -1.0, u_clip_far_distance * 4.0);
    float trace_length = min(min(edge_near_t.x, edge_near_t.y), min(edge_far_t.x, edge_far_t.y));
    // The far exit is behind toward-eye rays; they cross the near boundary instead.
#if defined(DISTANT_SCENE_ACTIVE)
    // Use the same clip range as the shared SSR depth texture.
    float depth_delta = toward_eye ? origin_clip.w - exp2(-u_ssr_depth_log2_near) : u_clip_far_distance - origin_clip.w;
    float depth_plane_t = depth_delta / abs(view_dir.z);
#else
    float depth_plane = toward_eye ? -1.0 : 1.0;
    float depth_plane_t = (depth_plane * origin_clip.w - origin_clip.z) / (direction_clip.z - depth_plane * direction_clip.w);
#endif // defined(DISTANT_SCENE_ACTIVE)
    trace_length = min(trace_length, depth_plane_t);

    vec4 exit_clip = origin_clip + direction_clip * trace_length;
    chord_span = exit_clip.xyz / exit_clip.w * 0.5 + 0.5 - chord_start_pos;
#if defined(DISTANT_SCENE_ACTIVE)
    // 1/w is affine in screen space and retains precision beyond the native far plane.
    chord_start_pos.z = 1.0 / origin_clip.w;
    chord_span.z = 1.0 / exit_clip.w - chord_start_pos.z;
#endif // defined(DISTANT_SCENE_ACTIVE)
    chord_exit_on_far_plane = !toward_eye && trace_length == depth_plane_t;
}

// Positive behind the surface. Both reciprocal view depths are affine along
// the projected ray over a planar face, so a secant works inside the bracket
// without sampling unrelated UV depth (which fails on slopes).
float DepthResidual(float surface_inverse_view_depth, float ray_inverse_view_depth) {
    return surface_inverse_view_depth - ray_inverse_view_depth;
}

// Localizes the accepted bracket and validates the refined intersection once.
// Bisection narrows the bracket; SSR_INTERPOLATION then lands on the sampled
// surface. Both consumers use this same refinement.
void RefineSSR(
        vec4 depth_mapping,
        vec3 bracket_previous_pos,
        vec3 bracket_sample_pos,
        float bracket_previous_ray_inverse_depth,
        float bracket_previous_surface_inverse_depth,
        float bracket_ray_inverse_depth,
        float bracket_surface_inverse_depth,
        float ray_start_depth,
        out vec3 hit_screen,
        out bool hit_valid,
        out bool hit_sky) {
    vec3 front_pos = bracket_previous_pos;
    vec3 behind_pos = bracket_sample_pos;
    float front_delta = DepthResidual(bracket_previous_surface_inverse_depth, bracket_previous_ray_inverse_depth);
    float behind_delta = DepthResidual(bracket_surface_inverse_depth, bracket_ray_inverse_depth);
    vec3 hit_pos;
#ifdef SSR_BISECT
    for (int j = 0; j < SSR_BISECT_STEPS; ++j) {
        vec3 mid_pos = 0.5 * (front_pos + behind_pos);
        float mid_delta = DepthResidual(
                ReadInverseViewDepthSample(mid_pos.xy, depth_mapping), SSRRayInverseDepth(mid_pos.z));
        if (mid_delta > 0.0) {
            behind_pos = mid_pos;
            behind_delta = mid_delta;
        } else {
            front_pos = mid_pos;
            front_delta = mid_delta;
        }
    }
#endif // SSR_BISECT
#ifdef SSR_INTERPOLATION
    float hit_fraction = saturate(-front_delta / max(behind_delta - front_delta, 1e-20));
    hit_pos = mix(front_pos, behind_pos, hit_fraction);
#else
    hit_pos = behind_pos;
#endif // SSR_INTERPOLATION
    float hit_surface_inverse_depth = ReadInverseViewDepthSample(hit_pos.xy, depth_mapping);
    hit_sky = DepthSampleIsSky(hit_surface_inverse_depth);
#if defined(DISTANT_SCENE_ACTIVE)
    bool before_far_plane = hit_pos.z > u_inv_clip_depth;
    float hit_ray_inverse_depth = max(hit_pos.z, u_inv_clip_depth);
#else
    bool before_far_plane = hit_pos.z < 1.0;
    float hit_ray_inverse_depth = SSRRayInverseDepth(saturate(hit_pos.z));
#endif // defined(DISTANT_SCENE_ACTIVE)
    if (hit_sky && before_far_plane) {
        MissSSRHit(hit_screen, hit_valid, hit_sky);
        return;
    }
    float hit_view_depth = 1.0 / hit_ray_inverse_depth;
    float travelled = abs(hit_view_depth - ray_start_depth);
    float depth_tolerance = SSR_TOL_SLOPE * travelled + SSR_TOL_BIAS;
    // |1/w_ray - 1/w_surface| = |w_surface - w_ray| / (w_ray * w_surface).
    if (abs(hit_surface_inverse_depth - hit_ray_inverse_depth)
            > depth_tolerance * hit_ray_inverse_depth * hit_surface_inverse_depth) {
        MissSSRHit(hit_screen, hit_valid, hit_sky);
        return;
    }

#if defined(DISTANT_SCENE_ACTIVE)
    hit_screen = vec3(hit_pos.xy, hit_ray_inverse_depth);
#else
    hit_screen = vec3(hit_pos.xy, hit_sky ? 1.0 : hit_pos.z);
#endif // defined(DISTANT_SCENE_ACTIVE)
    hit_valid = true;
}

// Reported at the chord's projected far-plane exit rather than the jittered
// march endpoint, so the sky sample does not inherit the trace dither.
// The caller owns the far-plane decision.
void SkyEndpointHit(vec2 exit_uv, out vec3 hit_screen, out bool hit_valid, out bool hit_sky) {
#if defined(DISTANT_SCENE_ACTIVE)
    hit_screen = vec3(exit_uv, u_inv_clip_depth);
#else
    hit_screen = vec3(exit_uv, 1.0);
#endif // defined(DISTANT_SCENE_ACTIVE)
    hit_valid = true;
    hit_sky = true;
}

bool ResolveSSRMissOrSky(
        vec4 depth_mapping,
        vec3 chord_start_pos,
        vec3 chord_span,
        bool chord_exit_on_far_plane,
        bool bracket_hit_found,
        float bracket_surface_inverse_depth,
        out vec3 hit_screen,
        out bool hit_valid,
        out bool hit_sky) {
    if (!bracket_hit_found || DepthSampleIsSky(bracket_surface_inverse_depth)) {
        if (chord_exit_on_far_plane) {
            vec2 exit_uv = chord_start_pos.xy + chord_span.xy;
            if (DepthSampleIsSky(ReadInverseViewDepthSample(exit_uv, depth_mapping))) {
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

// One chord march for both SSR consumers. Opaque receivers are already in the
// depth buffer, so origin_in_depth skips their initial occluded span; water and
// glass receivers start visible. The first front-to-behind crossing is refined
// and validated at the sampled surface.
// March budget: the caller's SSR_STEPS; bracket bisection: SSR_BISECT with
// SSR_BISECT_STEPS; final correction: the shared SSR_INTERPOLATION toggle.
void TraceSSR(
        vec3 view_origin,
        vec3 view_dir,
        float jitter,
        int step_budget,
        bool origin_in_depth,
        out vec3 hit_screen,
        out bool hit_valid,
        out bool hit_sky) {
#if defined(TAAU_ACTIVE)
    vec2 active_size = max(floor(u_render_res * SSR_DEPTH_IMAGE_SCALE), vec2(1.0));
    vec4 depth_mapping = vec4(active_size, 1.0 / vec2(textureSize(usam_ssr_depth, 0)));
#else
    vec4 depth_mapping = vec4(0.0);
#endif // defined(TAAU_ACTIVE)
    bool toward_eye = view_dir.z > 0.0;
    vec3 chord_start_pos;
    vec3 chord_span;
    bool chord_exit_on_far_plane;
    ComputeSSRChord(view_origin, view_dir, toward_eye, chord_start_pos, chord_span, chord_exit_on_far_plane);

    vec3 march_step = chord_span / float(step_budget - 1);
    vec3 sample_pos = chord_start_pos + march_step * jitter;
    float ray_start_depth = -view_origin.z;
    vec3 bracket_previous_pos = chord_start_pos;
    float bracket_previous_ray_inverse_depth = SSRRayInverseDepth(chord_start_pos.z);
    // The start surface seeds the refinement bracket for both consumers; only
    // origin_in_depth changes whether an already-occluded start is skipped.
    float bracket_previous_surface_inverse_depth = ReadInverseViewDepthSample(chord_start_pos.xy, depth_mapping);
    bool previous_behind = origin_in_depth
            && DepthSampleBeforeRay(bracket_previous_surface_inverse_depth, bracket_previous_ray_inverse_depth);
    float bracket_surface_inverse_depth = 0.0;
    float bracket_ray_inverse_depth = bracket_previous_ray_inverse_depth;
    bool bracket_hit_found = false;

    for (int i = 0; i < step_budget; ++i) {
        if (!ScreenUVInside(sample_pos.xy)) break;

        bracket_surface_inverse_depth = ReadInverseViewDepthSample(sample_pos.xy, depth_mapping);
        bracket_ray_inverse_depth = SSRRayInverseDepth(sample_pos.z);
        bool behind_surface = DepthSampleBeforeRay(bracket_surface_inverse_depth, bracket_ray_inverse_depth);
        if (behind_surface && !previous_behind) {
            bracket_hit_found = true;
            break;
        }

        bracket_previous_pos = sample_pos;
        bracket_previous_ray_inverse_depth = bracket_ray_inverse_depth;
        bracket_previous_surface_inverse_depth = bracket_surface_inverse_depth;
        previous_behind = origin_in_depth && behind_surface;
        sample_pos += march_step;
    }

    // A sky surface sample at the final step is the ray passing the far plane,
    // not geometry. The exit pixel owns the sky decision (the last march sample
    // rides the trace jitter); edge exits are misses.
    if (ResolveSSRMissOrSky(depth_mapping, chord_start_pos, chord_span, chord_exit_on_far_plane,
            bracket_hit_found, bracket_surface_inverse_depth, hit_screen, hit_valid, hit_sky)) {
        return;
    }

    RefineSSR(
        depth_mapping,
        bracket_previous_pos,
        sample_pos,
        bracket_previous_ray_inverse_depth,
        bracket_previous_surface_inverse_depth,
        bracket_ray_inverse_depth,
        bracket_surface_inverse_depth,
        ray_start_depth,
        hit_screen,
        hit_valid,
        hit_sky);
}
#endif // defined(SSR_DEPTH_ACTIVE)

#endif // LIB_RAYTRACE_SSR_SSR_GLSL
