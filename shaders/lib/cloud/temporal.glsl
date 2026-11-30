#ifndef LIB_CLOUD_TEMPORAL_GLSL
#define LIB_CLOUD_TEMPORAL_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/filters.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/core/noise.glsl"
#include "/lib/core/render_scale.glsl"
#include "/lib/cloud/checkerboard.glsl"

layout(r8) writeonly uniform image2D uimg_clouds_age;

// Reads go through the usam_clouds_age sampler alias: the texture path is cached,
// unlike the image-load path this pass would otherwise take per lookup.
int CloudLoadAge(ivec2 texel) {
    return int(texelFetch(usam_clouds_age, texel, 0).r * 255.0 + 0.5);
}

// colortex12-current / colortex8-history encoding: R = primary scattering,
// G = sky scattering, B = true T; colortex12 A is the traced flag (1 = traced
// this dispatch), and history validity lives in uimg_clouds_age, where 255
// marks a texel without cloud data.

// Camera-only reprojection: the stationary erosion and scrolling distribution are not a rigid flow.
bool CloudProjectToPrevious(vec3 view_dir_world, float distance_km, out vec2 previous_uv) {
    vec3 world_pos = view_dir_world * (distance_km * 1000.0);
    vec4 previous_view = gbufferPreviousModelView
        * vec4(world_pos + u_camera_delta, 1.0);
    vec4 previous_clip = gbufferPreviousProjection * previous_view;
    if (previous_clip.w <= 0.0) return false;
    vec3 previous_ndc = previous_clip.xyz / previous_clip.w;
    previous_uv = previous_ndc.xy * 0.5 + 0.5;
    return all(greaterThanEqual(previous_uv, vec2(0.0)))
        && all(lessThanEqual(previous_uv, vec2(1.0)));
}

// Active lower-left cloud rectangle in colortex12's deferred borrow (the
// non-translucent side), matching clouds_render.
ivec2 CloudCurrentImageSize() {
    return max(ivec2(u_render_res * CLOUD_CURRENT_SCALE), ivec2(1));
}

// Low-res texel centers sit at (id + r2_offset) * cell_size in full-res pixels, so lattice coordinates are valid centers.
vec2 CloudCurrentGridPosition(ivec2 full_res_texel) {
    vec2 low_size = vec2(CloudCurrentImageSize());
    vec2 cell_size = u_render_res / low_size;
#if CLOUD_TEMPORAL_UPSCALING == 1
    vec2 r2_offset = vec2(0.5);
#else
    vec2 r2_offset = R2Offset();
#endif
    return (vec2(full_res_texel) + 0.5) / cell_size - r2_offset;
}

vec4 CloudSampleCurrentBilinear(ivec2 full_res_texel) {
    vec2 low_size = vec2(CloudCurrentImageSize());
    vec2 low_texel_size = 1.0 / low_size;
    vec2 grid_position = CloudCurrentGridPosition(full_res_texel);
    vec2 current_uv = (grid_position + 0.5) * low_texel_size;
    current_uv = clamp(current_uv, 0.5 * low_texel_size, vec2(1.0) - 0.5 * low_texel_size);
    current_uv *= low_size / vec2(textureSize(colortex12, 0));
    return textureLod(colortex12, current_uv, 0.0);
}

// The reprojected center texel's age gates first; CR taps landing on no-data
// texels blend their stored clear-sky RGB within the filter weights, so the
// caller falls back only on a rejected center.
bool CloudHistorySample(vec2 previous_uv, out vec4 history) {
    ivec2 center_texel = clamp(ivec2(previous_uv * u_render_res), ivec2(0),
        ivec2(u_render_res) - 1);
    if (CloudLoadAge(center_texel) == 255) {
        history = vec4(0.0, 0.0, 1.0, 0.0);
        return false;
    }

#if defined(TAAU_ACTIVE)
    vec4 col = FastCatmullRom5Tap(colortex8, SceneTextureUV(previous_uv), u_view_pixel_size, 0.5);
#else
    vec4 col = FastCatmullRom5Tap(colortex8, previous_uv, u_view_pixel_size, 0.5,
        0.5 * u_view_pixel_size, (u_render_res - 0.5) * u_view_pixel_size);
#endif
    history = col;
    return true;
}

vec4 CloudAccumulate(vec4 current, vec4 history, int pixel_age) {
    float alpha = 1.0 / float(min(pixel_age + 1, CLOUD_HISTORY_FRAMES));
    vec4 result;
    result.xy = mix(history.xy, current.xy, alpha);
    result.z = mix(history.z, current.z, alpha);
    result.w = 0.0;
    return result;
}

#if CLOUD_RECONSTRUCTION_MODE == 1 && CLOUD_TEMPORAL_UPSCALING > 1

// Provisional spatial fill; phase_offset is uniform per frame and already evaluated by the caller.
vec4 CloudCheckerboardCurrent(ivec2 full_res_texel, ivec2 phase_offset) {
    vec2 grid = (vec2(full_res_texel) - vec2(phase_offset))
        / float(CLOUD_TEMPORAL_UPSCALING);
    ivec2 base = ivec2(floor(grid));
    vec2 fraction = grid - vec2(base);
    ivec2 grid_max = CloudCheckerboardSize() - 1;
    vec4 frame_sum = vec4(0.0);
    float weight_sum = 0.0;
    vec4 result = vec4(0.0, 0.0, 1.0, 0.0);
    for (int y = 0; y < 2; ++y) {
        for (int x = 0; x < 2; ++x) {
            float weight = (x == 0 ? 1.0 - fraction.x : fraction.x)
                * (y == 0 ? 1.0 - fraction.y : fraction.y);
            if (weight <= 0.0) continue;
            ivec2 texel = clamp(base + ivec2(x, y), ivec2(0), grid_max);
            vec4 sample_value = texelFetch(colortex12, texel, 0);
            if (!(sample_value.a > 0.0)) continue;
            frame_sum += sample_value * weight;
            weight_sum += weight;
        }
    }
    if (weight_sum > 0.0) {
        result = frame_sum / weight_sum;
    }
    return result;
}

// Filter taps clamp to the scene rectangle.
bool CloudCheckerboardHistory(vec2 previous_uv, out vec4 history) {
    ivec2 center = clamp(ivec2(previous_uv * u_render_res), ivec2(0), ivec2(u_render_res) - 1);
    if (CloudLoadAge(center) == 255) {
        history = vec4(0.0, 0.0, 1.0, 0.0);
        return false;
    }
    vec4 filtered = FastCatmullRom5Tap(colortex8, previous_uv * u_render_scale,
        u_view_pixel_size, 0.5, 0.5 * u_view_pixel_size,
        (u_render_res - 0.5) * u_view_pixel_size);
    history = vec4(max(filtered.xy, vec2(0.0)), saturate(filtered.z), 0.0);
    return true;
}

// Age counts consecutive accepted screen frames, not transported observations; the first full cycle replaces provisional fills.
vec4 CloudCheckerboardAccumulate(vec4 current, vec4 history, int pixel_age) {
    if (pixel_age < CLOUD_CHECKERBOARD_AREA) return current;
    float dense_alpha = 1.0 / float(min(pixel_age + 1, CLOUD_HISTORY_FRAMES));
    // Exact multiplies instead of pow: avoids the exp2/log2 chain and its negative-base hazard.
    float retained = 1.0 - dense_alpha;
#if CLOUD_TEMPORAL_UPSCALING == 2
    float retained2 = retained * retained;
    float decayed = retained2 * retained2;
#elif CLOUD_TEMPORAL_UPSCALING == 3
    float retained2 = retained * retained;
    float retained4 = retained2 * retained2;
    float decayed = retained4 * retained4 * retained;
#else
    float retained2 = retained * retained;
    float retained4 = retained2 * retained2;
    float retained8 = retained4 * retained4;
    float decayed = retained8 * retained8;
#endif
    float alpha = 1.0 - decayed;
    vec4 result;
    // Transmittance must average arithmetically with the same observation weights as scattering;
    // a geometric mean darkens silhouettes without a matching scattering change.
    result.xy = mix(history.xy, current.xy, alpha);
    result.z = mix(history.z, current.z, alpha);
    result.w = 0.0;
    return result;
}

#endif

#endif // LIB_CLOUD_TEMPORAL_GLSL
