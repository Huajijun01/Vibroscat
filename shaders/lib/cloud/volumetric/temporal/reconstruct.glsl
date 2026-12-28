#ifndef LIB_CLOUD_VOLUMETRIC_TEMPORAL_RECONSTRUCT_GLSL
#define LIB_CLOUD_VOLUMETRIC_TEMPORAL_RECONSTRUCT_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/cloud/volumetric/temporal/grid.glsl"
#include "/lib/geometry/coordinates.glsl"

// RGB goes to colortex8 and normalized age to colortex14. Code 255 marks no data.
const vec4 CLOUD_EMPTY_FRAME = vec4(0.0, 0.0, 1.0, 1.0);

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

// Six-point Lagrange interpolation along each axis. The two inner weights
// have ratio (1-f):f, so both axes share a single bilinear center.
vec3 CloudFilterHistory(vec2 pixel) {
    vec2 base = floor(pixel - 0.5) + 0.5;
    vec2 f = pixel - base;
    vec2 left = 1.0 + f;
    vec2 right = 2.0 - f;
    vec2 scale = f * (1.0 - f) * (1.0 / 120.0);
    vec2 outer = scale * left * right;
    vec2 inner = -5.0 * scale * (left + 1.0) * (right + 1.0);
    vec2 w0 = outer * (right + 1.0);
    vec2 w1 = inner * right;
    vec2 w4 = inner * left;
    vec2 w5 = outer * (left + 1.0);
    vec2 high = u_render_res - 0.5;
    vec2 uv = clamp(pixel, vec2(0.5), high) * u_view_pixel_size;
    vec2 p0 = max(base - 2.0, vec2(0.5)) * u_view_pixel_size;
    vec2 p1 = max(base - 1.0, vec2(0.5)) * u_view_pixel_size;
    vec2 p4 = min(base + 2.0, high) * u_view_pixel_size;
    vec2 p5 = min(base + 3.0, high) * u_view_pixel_size;
    vec3 center = textureLod(colortex8, uv, 0.0).rgb;
    vec3 filtered = center * (1.0 - dot(w0 + w1 + w4 + w5, vec2(1.0)));
    filtered += textureLod(colortex8, vec2(p0.x, uv.y), 0.0).rgb * w0.x;
    filtered += textureLod(colortex8, vec2(p1.x, uv.y), 0.0).rgb * w1.x;
    filtered += textureLod(colortex8, vec2(p4.x, uv.y), 0.0).rgb * w4.x;
    filtered += textureLod(colortex8, vec2(p5.x, uv.y), 0.0).rgb * w5.x;
    filtered += textureLod(colortex8, vec2(uv.x, p0.y), 0.0).rgb * w0.y;
    filtered += textureLod(colortex8, vec2(uv.x, p1.y), 0.0).rgb * w1.y;
    filtered += textureLod(colortex8, vec2(uv.x, p4.y), 0.0).rgb * w4.y;
    filtered += textureLod(colortex8, vec2(uv.x, p5.y), 0.0).rgb * w5.y;
    return vec3(max(filtered.xy, vec2(0.0)), saturate(filtered.z));
}

int CloudHistorySample(ivec2 texel, vec3 view_dir_world, float distance_km, out vec3 history) {
    vec2 pixel = vec2(texel) + 0.5;
    ivec2 center = texel;
    if (!u_cloud_history_static) {
        vec2 previous_uv;
        if (!CloudProjectToPrevious(view_dir_world, distance_km, previous_uv)) return 0;
        pixel = previous_uv * u_render_res;
        center = min(ivec2(pixel), ivec2(u_render_res) - 1);
    }
    int age = int(texelFetch(colortex14, center, 0).r * 255.0 + 0.5);
    if (age == 0 || age == 255) return 0;
    history = u_cloud_history_static ? texelFetch(colortex8, texel, 0).rgb : CloudFilterHistory(pixel);
    return age;
}

#if CLOUD_RECONSTRUCTION_MODE == 1 && CLOUD_TEMPORAL_UPSCALING > 1

vec4 CloudCheckerboardFill(ivec2 texel, ivec2 phase_offset, ivec2 grid_size, ivec2 image_size, bool first_frame) {
    vec2 pixel = (vec2(texel) - vec2(phase_offset)) / float(CLOUD_TEMPORAL_UPSCALING) + 0.5;
    vec2 high = vec2(grid_size) - 0.5;
    vec2 pixel_size = 1.0 / vec2(image_size);
    if (!first_frame) {
        return textureLod(usam_clouds_current, clamp(pixel, vec2(0.5), high) * pixel_size, 0.0);
    }
    vec2 lo = clamp(pixel - 0.5, vec2(0.5), high) * pixel_size;
    vec2 hi = clamp(pixel + 0.5, vec2(0.5), high) * pixel_size;
    vec4 sum = textureLod(usam_clouds_current, lo, 0.0);
    sum += textureLod(usam_clouds_current, vec2(hi.x, lo.y), 0.0);
    sum += textureLod(usam_clouds_current, vec2(lo.x, hi.y), 0.0);
    sum += textureLod(usam_clouds_current, hi, 0.0);
    return sum * 0.25;
}

float CloudCheckerboardWeight(int age) {
    // Three cycles of provisional confidence keep the first sparse updates from dominating the fill.
    int horizon = min(max(age + 1, 3 * CLOUD_CHECKERBOARD_AREA), CLOUD_HISTORY_FRAMES);
    float dense_alpha = 1.0 / float(horizon);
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
    return 1.0 - decayed;
}

#endif // CLOUD_RECONSTRUCTION_MODE == 1 && CLOUD_TEMPORAL_UPSCALING > 1

vec4 CloudReconstruct(ivec2 texel, vec3 view_dir_world, float distance_km) {
    ivec2 image_size = textureSize(usam_clouds_current, 0);
    if (any(equal(image_size, ivec2(0)))) return CLOUD_EMPTY_FRAME;
    vec3 history;
    int age = CloudHistorySample(texel, view_dir_world, distance_km, history);
#if CLOUD_RECONSTRUCTION_MODE == 1 && CLOUD_TEMPORAL_UPSCALING > 1
    ivec2 phase_offset = CloudCheckerboardOffset();
    ivec2 grid_size = CloudCheckerboardSize(image_size);
    if (age < min(CLOUD_CHECKERBOARD_AREA, CLOUD_HISTORY_FRAMES)) {
        vec4 fill = CloudCheckerboardFill(texel, phase_offset, grid_size, image_size, age == 0);
        if (fill.a > 0.0) {
            // Untraced taps contribute unit transmittance and zero scattering.
            vec3 current = vec3(fill.xy, fill.z - 1.0 + fill.a) / fill.a;
            history = age == 0 ? current : mix(history, current, 1.0 / float(age + 1));
        } else if (age == 0) {
            return CLOUD_EMPTY_FRAME;
        }
    } else {
        ivec2 cell = CloudCheckerboardCell(texel);
        if (all(lessThan(cell, grid_size)) && all(equal(texel - cell * CLOUD_TEMPORAL_UPSCALING, phase_offset))) {
            vec4 current = texelFetch(usam_clouds_current, cell, 0);
            if (current.a > 0.0) history = mix(history, current.rgb, CloudCheckerboardWeight(age));
        }
    }
#else
    vec2 high = vec2(min(CloudCurrentImageSize(), image_size)) - 0.5;
    vec2 pixel = clamp(CloudCurrentGridPosition(texel) + 0.5, vec2(0.5), high);
    vec4 sample_value = textureLod(usam_clouds_current, pixel / vec2(image_size), 0.0);
    if (sample_value.a > 0.0) {
        vec3 current = vec3(sample_value.xy, sample_value.z - 1.0 + sample_value.a) / sample_value.a;
        history = age == 0 ? current : mix(history, current, 1.0 / float(min(age + 1, CLOUD_HISTORY_FRAMES)));
    } else if (age == 0) {
        return CLOUD_EMPTY_FRAME;
    }
#endif // CLOUD_RECONSTRUCTION_MODE == 1 && CLOUD_TEMPORAL_UPSCALING > 1
    return vec4(history, float(min(age + 1, CLOUD_HISTORY_FRAMES)) * (1.0 / 255.0));
}

#endif // LIB_CLOUD_VOLUMETRIC_TEMPORAL_RECONSTRUCT_GLSL
