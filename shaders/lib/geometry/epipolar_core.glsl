#ifndef LIB_GEOMETRY_EPIPOLAR_CORE_GLSL
#define LIB_GEOMETRY_EPIPOLAR_CORE_GLSL
// Epipolar parametrization: rays sampled along light-direction slices, unwarped per pixel.
#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"

// Air stores normalized E in the shared images, underwater additive radiance; only the
// active medium owns them. composite1 -> composite2 compute -> composite2 fragment.

#include "/lib/geometry/coordinates.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/color/color_conversion.glsl"

#if defined(EPIPOLAR_ACTIVE)

// Underwater occupies a bounded lower-left rectangle of the images; every active texel
// is rewritten each frame, neither medium consumes history.
int SliceCount() {
#if defined(WATER_EPIPOLAR_ACTIVE)
    if (isEyeInWater == 1) return min(EPIPOLAR_SLICES, 512);
#endif // defined(WATER_EPIPOLAR_ACTIVE)
    return EPIPOLAR_SLICES;
}

int SampleCount() {
#if defined(WATER_EPIPOLAR_ACTIVE)
    if (isEyeInWater == 1) return min(EPIPOLAR_SAMPLES, 256);
#endif // defined(WATER_EPIPOLAR_ACTIVE)
    return EPIPOLAR_SAMPLES;
}

// Shared by every epipolar depth/key fetch; clamping to texel centers keeps truncation
// inside the viewport at both edges.
ivec2 ScreenTexel(vec2 uv01) {
    return ivec2(clamp(uv01 * u_render_res, vec2(0.5), u_render_res - vec2(0.5)));
}

// Pole = the light's projective screen position: behind the camera it mirrors (lines
// stay valid); at clip.w ~ 0 it is at infinity (lines become parallel).
vec2 LightNDC(out bool pole_in_screen) {
    vec3 light_dir_view = ViewLightDir();
#if defined(WATER_EPIPOLAR_ACTIVE)
    if (isEyeInWater == 1) light_dir_view = u_view_sun_dir;
#endif // defined(WATER_EPIPOLAR_ACTIVE)
    vec4 clip = gbufferProjection * vec4(light_dir_view, 0.0);
    float side = clip.w >= 0.0 ? 1.0 : -1.0;
    pole_in_screen = clip.w > 1e-6 && abs(clip.x) <= clip.w && abs(clip.y) <= clip.w;
    return clip.xy / max(abs(clip.w), 1e-6) * side;
}

// Uniform perimeter placement keeps slice coverage even with a far/infinite pole.
vec2 SliceExit(int slice) {
    float f = (float(slice) + 0.5) / float(SliceCount());
    int sector = clamp(int(f * 4.0), 0, 3);
    float s = fract(f * 4.0);
    if (sector == 0) return vec2(-1.0, 1.0 - 2.0 * s);
    if (sector == 1) return vec2(-1.0 + 2.0 * s, -1.0);
    if (sector == 2) return vec2(1.0, -1.0 + 2.0 * s);
    return vec2(1.0 - 2.0 * s, 1.0);
}

// Other rect crossing of the line through origin and dir (origin is itself a
// boundary crossing; zero dir components degrade to +/-inf, tolerated by the slab test).
vec2 BoundaryHit(vec2 origin, vec2 dir) {
    // A 0 * inf NaN here would invalidate the whole slice near axis-parallel light directions.
    vec2 tmin = vec2(-1e30);
    vec2 tmax = vec2( 1e30);
    if (abs(dir.x) > 1e-6) {
        vec2 tx = vec2((-1.0 - origin.x) / dir.x, ( 1.0 - origin.x) / dir.x);
        tmin.x = min(tx.x, tx.y);
        tmax.x = max(tx.x, tx.y);
    }
    if (abs(dir.y) > 1e-6) {
        vec2 ty = vec2((-1.0 - origin.y) / dir.y, ( 1.0 - origin.y) / dir.y);
        tmin.y = min(ty.x, ty.y);
        tmax.y = max(ty.x, ty.y);
    }
    float t_far = min(tmax.x, tmax.y);
    float t_other = t_far > 1e-4 ? t_far : max(tmin.x, tmin.y);
    return origin + dir * t_other;
}

#if defined(EPIPOLAR_POLE_VARYING)
// Gather order: lower/upper on slice0 then slice1; linear filtering, clamp-to-edge.
vec4 GatherKeys(vec2 uv, bool wraps) {
    if (!wraps) return textureGather(usam_epipolar_term, uv, 3).wxzy;
    float half_texel = 0.5 / float(EPIPOLAR_SLICES);
    vec2 left = textureGather(usam_epipolar_term, vec2(uv.x - half_texel, uv.y), 3).wx;
    vec2 right = textureGather(usam_epipolar_term, vec2(half_texel, uv.y), 3).wx;
    return vec4(left, right);
}

// Equal errors retain the first corner, including across successive footprints.
void SelectKey(vec4 keys, float pixel_key, int slice0, int row, inout float best_error, inout ivec2 closest_texel) {
    vec4 scale_z = max(vec4(max(pixel_key, u_epipolar_key_scale)), keys);
    vec4 error = abs(vec4(pixel_key) - keys) / scale_z;
    error = mix(vec4(1e30), error, greaterThan(keys, vec4(0.0)));
    vec2 per_slice = min(error.xz, error.yw);
    float candidate = min(per_slice.x, per_slice.y);
    if (candidate < best_error) {
        best_error = candidate;
        bool right = per_slice.y < per_slice.x;
        bool upper = right ? error.w < error.z : error.y < error.x;
        closest_texel = ivec2((slice0 + int(right)) & (SliceCount() - 1), row + int(upper));
    }
}

vec2 EpipolarGridPosition(vec2 ndc, int slice_count, int sample_count) {
    vec2 pole = v_epipolar_pole;
    vec2 delta = ndc - pole;
    vec2 magnitude = max(abs(delta), vec2(1e-10));
    bvec2 negative = lessThan(delta, vec2(0.0));
    vec2 forward_bounds = mix(vec2(1.0) - ndc, ndc + vec2(1.0), negative);
    bool exit_x = forward_bounds.x * magnitude.y < forward_bounds.y * magnitude.x;
    float exit_bound = exit_x ? forward_bounds.x : forward_bounds.y;
    float exit_magnitude = exit_x ? magnitude.x : magnitude.y;
    float to_exit = exit_bound / exit_magnitude;
    vec2 exit_point = ndc + delta * to_exit;
    // Edge midpoints run from 0.5 on the left through 3.5 at the top.
    vec2 along_edge = exit_point.yx * vec2(-0.5, 0.5);
    vec2 perimeter_xy = mix(vec2(2.5, 3.5) - along_edge, vec2(0.5, 1.5) + along_edge, negative);
    float perimeter = exit_x ? perimeter_xy.x : perimeter_xy.y;
    float slice_f = perimeter * (0.25 * float(slice_count)) - 0.5;
    // For an in-screen pole this exactly inverts the producer grid; outside the screen
    // it follows the continuous entry/exit ray (finite-grid approximation).
    float t;
    if (v_epipolar_pole_in_screen != 0) {
        float pole_bound = exit_x ? (negative.x ? 1.0 + pole.x : 1.0 - pole.x) : (negative.y ? 1.0 + pole.y : 1.0 - pole.y);
        t = exit_magnitude / max(pole_bound, 1e-6);
    } else {
        vec2 backward_bounds = vec2(2.0) - forward_bounds;
        bool entry_x = backward_bounds.x * magnitude.y < backward_bounds.y * magnitude.x;
        float entry_bound = entry_x ? backward_bounds.x : backward_bounds.y;
        float entry_magnitude = entry_x ? magnitude.x : magnitude.y;
        float entry_weight = entry_bound * exit_magnitude;
        t = entry_weight / max(entry_weight + exit_bound * entry_magnitude, 1e-20);
    }
    return vec2(slice_f, saturate(t) * float(sample_count - 1));
}

vec3 SampleEpipolarTerm(vec2 ndc, float pixel_key, vec3 fallback) {
    int slice_count = SliceCount();
    int sample_count = SampleCount();
    vec2 grid = EpipolarGridPosition(ndc, slice_count, sample_count);
    // The first half-slice starts at -0.5. Wrap the integer index only.
    int slice0 = int(floor(grid.x)) & (slice_count - 1);
    bool wraps = slice0 == slice_count - 1;
    int row = min(int(grid.y), sample_count - 2);
    vec2 blend = vec2(fract(grid.x), grid.y - float(row));
    vec2 footprint_uv = vec2(slice0 + 1, row + 1) / vec2(EPIPOLAR_SLICES, EPIPOLAR_SAMPLES);
    vec4 keys = GatherKeys(footprint_uv, wraps);
    bvec4 valid = greaterThan(keys, vec4(0.0));
    vec4 distance_z = abs(vec4(pixel_key) - keys);
    vec4 tolerance_z = EPIPOLAR_DEPTH_TOLERANCE * max(vec4(pixel_key), max(keys, vec4(u_epipolar_key_scale)));
    vec2 uv = (grid + 0.5) / vec2(EPIPOLAR_SLICES, EPIPOLAR_SAMPLES);
    vec3 filtered = textureLod(usam_epipolar_term, uv, 0.0).rgb;
    if (!wraps && all(valid) && all(lessThanEqual(distance_z, tolerance_z))) {
        return filtered;
    }
    vec4 spatial = vec2(1.0 - blend.x, blend.x).xxyy * vec2(1.0 - blend.y, blend.y).xyxy;
    vec4 weight = tolerance_z / max(distance_z, tolerance_z);
    weight *= weight;
    weight *= weight;
    weight = mix(vec4(0.0), weight * spatial, valid);
    float total = dot(weight, vec4(1.0));
    if (total >= 1e-4) {
        if (!wraps) {
            vec4 red = textureGather(usam_epipolar_term, footprint_uv, 0).wxzy;
            vec4 green = textureGather(usam_epipolar_term, footprint_uv, 1).wxzy;
            vec4 blue = textureGather(usam_epipolar_term, footprint_uv, 2).wxzy;
            return vec3(dot(red, weight), dot(green, weight), dot(blue, weight)) / total;
        }
        vec4 a = texelFetch(usam_epipolar_term, ivec2(slice0, row), 0);
        vec4 b = texelFetch(usam_epipolar_term, ivec2(slice0, row + 1), 0);
        vec4 c = texelFetch(usam_epipolar_term, ivec2(0, row), 0);
        vec4 d = texelFetch(usam_epipolar_term, ivec2(0, row + 1), 0);
        return (a.rgb * weight.x + b.rgb * weight.y + c.rgb * weight.z + d.rgb * weight.w) / total;
    }
    if (pixel_key <= 0.0) return fallback;
    float best_error = 1e30;
    ivec2 closest_texel = ivec2(slice0, row);
    SelectKey(keys, pixel_key, slice0, row, best_error, closest_texel);
    for (int offset = 2; offset <= EPIPOLAR_EDGE_EXTEND; offset += 2) {
        int below = max(row - offset, 0);
        int above = min(row + offset, sample_count - 2);
        vec4 lower_keys = GatherKeys(vec2(footprint_uv.x, float(below + 1) / float(EPIPOLAR_SAMPLES)), wraps);
        vec4 upper_keys = GatherKeys(vec2(footprint_uv.x, float(above + 1) / float(EPIPOLAR_SAMPLES)), wraps);
        SelectKey(lower_keys, pixel_key, slice0, below, best_error, closest_texel);
        SelectKey(upper_keys, pixel_key, slice0, above, best_error, closest_texel);
        if (best_error <= EPIPOLAR_DEPTH_TOLERANCE) break;
    }
    return best_error < 1e30 ? texelFetch(usam_epipolar_term, closest_texel, 0).rgb : fallback;
}
#endif // defined(EPIPOLAR_POLE_VARYING)

#endif // defined(EPIPOLAR_ACTIVE)
#endif // LIB_GEOMETRY_EPIPOLAR_CORE_GLSL
