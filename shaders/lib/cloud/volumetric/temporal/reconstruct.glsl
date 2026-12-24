#ifndef LIB_CLOUD_VOLUMETRIC_TEMPORAL_RECONSTRUCT_GLSL
#define LIB_CLOUD_VOLUMETRIC_TEMPORAL_RECONSTRUCT_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/catmull_rom.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/core/render_scale.glsl"
#include "/lib/cloud/volumetric/temporal/grid.glsl"
#include "/lib/geometry/coordinates.glsl"

layout(r8) writeonly uniform image2D uimg_clouds_age;

const vec4 CLOUD_EMPTY_FRAME = vec4(0.0, 0.0, 1.0, 0.0);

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
// The previous camera is rigid and its projection keeps the sparse perspective form ViewToClip states.
bool CloudProjectToPrevious(vec3 view_dir_world, float distance_km, out vec2 previous_uv) {
    vec3 world_pos = view_dir_world * (distance_km * 1000.0) + u_camera_delta;
    vec3 previous_view = mat3(gbufferPreviousModelView) * world_pos + gbufferPreviousModelView[3].xyz;
    vec4 previous_clip = ViewToClip(gbufferPreviousProjection, previous_view);
    if (previous_clip.w <= 0.0) return false;
    vec3 previous_ndc = previous_clip.xyz / previous_clip.w;
    previous_uv = previous_ndc.xy * 0.5 + 0.5;
    return all(greaterThanEqual(previous_uv, vec2(0.0))) && all(lessThanEqual(previous_uv, vec2(1.0)));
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

// At an unchanged pixel center all four outer Catmull-Rom weights vanish.
bool CloudHistoryAtPixelCenter(float entry_km) {
    return u_camera_delta == vec3(0.0)
        && gbufferPreviousModelView[3].xyz == vec3(0.0)
        && mat3(gbufferPreviousModelView) == mat3(gbufferModelView)
        && gbufferPreviousProjection[0].x == gbufferProjection[0].x
        && gbufferPreviousProjection[1].y == gbufferProjection[1].y
        && entry_km > 0.0;
}

// The reprojected center texel's age gates first; CR taps landing on no-data
// texels blend their stored clear-sky RGB within the filter weights, so the
// caller falls back only on a rejected center.
bool CloudHistorySample(ivec2 texel, vec3 view_dir_world, float entry_km, out vec4 history) {
    if (CloudHistoryAtPixelCenter(entry_km)) {
        history = texelFetch(colortex8, texel, 0);
        return true;
    }
    vec2 previous_uv;
    if (!CloudProjectToPrevious(view_dir_world, entry_km, previous_uv)) return false;
    ivec2 center_texel = clamp(ivec2(previous_uv * u_render_res), ivec2(0), ivec2(u_render_res) - 1);
    if (CloudLoadAge(center_texel) == 255) {
        history = vec4(0.0, 0.0, 1.0, 0.0);
        return false;
    }

#if defined(TAAU_ACTIVE)
    vec4 col = FastCatmullRom5Tap(colortex8, SceneTextureUV(previous_uv), u_view_pixel_size, 0.5);
#else
    vec4 col = FastCatmullRom5Tap(colortex8, previous_uv, u_view_pixel_size, 0.5, 0.5 * u_view_pixel_size, (u_render_res - 0.5) * u_view_pixel_size);
#endif // defined(TAAU_ACTIVE)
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
    vec2 grid = (vec2(full_res_texel) - vec2(phase_offset)) / float(CLOUD_TEMPORAL_UPSCALING);
    ivec2 base = ivec2(floor(grid));
    vec2 fraction = grid - vec2(base);
    ivec2 grid_max = CloudCheckerboardSize() - 1;
    vec2 weight_x = vec2(1.0 - fraction.x, fraction.x);
    vec2 weight_y = vec2(1.0 - fraction.y, fraction.y);
    vec4 tap00 = texelFetch(colortex12, clamp(base, ivec2(0), grid_max), 0);
    vec4 tap10 = texelFetch(colortex12, clamp(base + ivec2(1, 0), ivec2(0), grid_max), 0);
    vec4 tap01 = texelFetch(colortex12, clamp(base + ivec2(0, 1), ivec2(0), grid_max), 0);
    vec4 tap11 = texelFetch(colortex12, clamp(base + ivec2(1, 1), ivec2(0), grid_max), 0);
    vec4 weight = vec4(weight_x.x * weight_y.x, weight_x.y * weight_y.x, weight_x.x * weight_y.y, weight_x.y * weight_y.y);
    weight *= vec4(step(0.5, tap00.a), step(0.5, tap10.a), step(0.5, tap01.a), step(0.5, tap11.a));
    vec4 frame_sum = tap00 * weight.x + tap10 * weight.y + tap01 * weight.z + tap11 * weight.w;
    float weight_sum = weight.x + weight.y + weight.z + weight.w;
    return weight_sum > 0.0 ? frame_sum / weight_sum : vec4(0.0, 0.0, 1.0, 0.0);
}

bool CloudCheckerboardHistory(ivec2 texel, int pixel_age, vec3 view_dir_world, float entry_km, out vec4 history) {
    vec4 filtered;
    if (CloudHistoryAtPixelCenter(entry_km)) {
        if (pixel_age == 0) return false;
        filtered = texelFetch(colortex8, texel, 0);
    } else {
        vec2 previous_uv;
        if (!CloudProjectToPrevious(view_dir_world, entry_km, previous_uv)) return false;
        ivec2 center = clamp(ivec2(previous_uv * u_render_res), ivec2(0), ivec2(u_render_res) - 1);
        int center_age = CloudLoadAge(center);
        if (center_age == 0 || center_age == 255) return false;
        filtered = FastCatmullRom5Tap(
            colortex8,
            previous_uv * u_render_scale,
            u_view_pixel_size,
            0.5,
            0.5 * u_view_pixel_size,
            (u_render_res - 0.5) * u_view_pixel_size);
    }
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
#endif // CLOUD_TEMPORAL_UPSCALING == 2
    float alpha = 1.0 - decayed;
    vec4 result;
    // Transmittance must average arithmetically with the same observation weights as scattering;
    // a geometric mean darkens silhouettes without a matching scattering change.
    result.xy = mix(history.xy, current.xy, alpha);
    result.z = mix(history.z, current.z, alpha);
    result.w = 0.0;
    return result;
}

#endif // CLOUD_RECONSTRUCTION_MODE == 1 && CLOUD_TEMPORAL_UPSCALING > 1

vec4 CloudRejectTexel(ivec2 texel) {
    imageStore(uimg_clouds_age, texel, vec4(1.0));
    return CLOUD_EMPTY_FRAME;
}

vec4 CloudReconstruct(ivec2 texel, vec3 view_dir_world, float entry_km) {
    int pixel_age = CloudLoadAge(texel);
    // 255 marks no-data and restarts accumulation like the previous age-0 miss.
    if (pixel_age == 255) pixel_age = 0;
    int new_age = 1;
    vec4 accumulated = CLOUD_EMPTY_FRAME;
#if CLOUD_RECONSTRUCTION_MODE == 1 && CLOUD_TEMPORAL_UPSCALING > 1
    ivec2 phase_offset = CloudCheckerboardOffset();
    ivec2 cell = CloudCheckerboardCell(texel);
    bool aligned = all(equal(texel - cell * CLOUD_TEMPORAL_UPSCALING, phase_offset));
    vec4 current_frame = CLOUD_EMPTY_FRAME;
    if (aligned) {
        current_frame = texelFetch(colortex12, cell, 0);
    }
    vec4 history;
    bool has_history = CloudCheckerboardHistory(texel, pixel_age, view_dir_world, entry_km, history);
    bool has_fresh = aligned && current_frame.a > 0.0;
    if (has_history) {
        // History age keeps counting across camera motion; reprojection handles rotation.
        if (has_fresh) {
            accumulated = CloudCheckerboardAccumulate(current_frame, history, pixel_age);
        } else {
            // Non-fresh texels keep history: sparse checkerboard neighbors lose retained detail.
            accumulated = history;
        }
        new_age = min(pixel_age + 1, max(CLOUD_HISTORY_FRAMES, CLOUD_CHECKERBOARD_AREA + 1));
    } else {
        if (!has_fresh) {
            current_frame = CloudCheckerboardCurrent(texel, phase_offset);
        }
        accumulated = current_frame;
    }
#else
    vec4 current_frame = CloudSampleCurrentBilinear(texel);
    accumulated = current_frame;
    if (current_frame.w > 0.0 && pixel_age > 0) {
        vec4 history;
        if (CloudHistorySample(texel, view_dir_world, entry_km, history)) {
            accumulated = CloudAccumulate(current_frame, history, pixel_age);
            new_age = min(pixel_age + 1, CLOUD_HISTORY_FRAMES);
        }
    }
#endif // CLOUD_RECONSTRUCTION_MODE == 1 && CLOUD_TEMPORAL_UPSCALING > 1
    if (new_age != pixel_age) {
        imageStore(uimg_clouds_age, texel, vec4(float(new_age) * (1.0 / 255.0), 0.0, 0.0, 0.0));
    }
    return accumulated;
}

#endif // LIB_CLOUD_VOLUMETRIC_TEMPORAL_RECONSTRUCT_GLSL
