#ifndef LIB_POST_EASTER_EGG_GLSL
#define LIB_POST_EASTER_EGG_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"

#ifdef INFO_EASTER_EGG

const vec3 EASTER_EGG_SHADOW = vec3(0.015, 0.022, 0.040);
// Subtle phone-camera finish: warm balance, gentle contrast, lens vignette and static fine grain.
const vec3 EASTER_EGG_WARM_GAIN = vec3(1.035, 1.012, 0.962);
const vec3 EASTER_EGG_LUMA_WEIGHTS = vec3(0.2126, 0.7152, 0.0722);
const float EASTER_EGG_SATURATION = 1.07;
const float EASTER_EGG_CONTRAST = 0.12;
const float EASTER_EGG_VIGNETTE_STRENGTH = 0.15;
const float EASTER_EGG_GRAIN_STRENGTH = 0.014;
const int EASTER_EGG_WATERMARK_WIDTH = 240;
const int EASTER_EGG_WATERMARK_HEIGHT = 94;

vec4 EasterEggWatermarkTexel(ivec2 cell) {
    if (cell.x < 0 || cell.x >= EASTER_EGG_WATERMARK_WIDTH ||
            cell.y < 0 || cell.y >= EASTER_EGG_WATERMARK_HEIGHT) {
        return vec4(0.0);
    }
    ivec2 texel = ivec2(cell.x, EASTER_EGG_WATERMARK_HEIGHT - 1 - cell.y);
    return texelFetch(utex_easter_egg_watermark, texel, 0);
}

float EasterEggGrain(vec2 pixel) {
    vec3 p = fract(vec3(pixel.xyx) * 0.1031);
    p += dot(p, p.yzx + 33.33);
    return fract((p.x + p.y) * p.z);
}

vec3 ApplyEasterEggFinish(vec3 color, vec2 frag_coord) {
    color = clamp(color * EASTER_EGG_WARM_GAIN, 0.0, 1.0);

    float luma = dot(color, EASTER_EGG_LUMA_WEIGHTS);
    color = clamp(mix(vec3(luma), color, EASTER_EGG_SATURATION), 0.0, 1.0);

    vec3 curved = color * color * (3.0 - 2.0 * color);
    color = mix(color, curved, EASTER_EGG_CONTRAST);

    vec2 centered = frag_coord * u_view_pixel_size * 2.0 - 1.0;
    float vignette = smoothstep(0.55, 1.35, length(centered));
    color *= 1.0 - EASTER_EGG_VIGNETTE_STRENGTH * vignette;

    float grain = EasterEggGrain(floor(frag_coord)) - 0.5;
    float grain_weight = 0.35 + 0.65 * (1.0 - dot(color, EASTER_EGG_LUMA_WEIGHTS));
    color += grain * EASTER_EGG_GRAIN_STRENGTH * grain_weight;

    return clamp(color, 0.0, 1.0);
}

vec3 ApplyEasterEggWatermark(vec3 color, vec2 frag_coord) {
    float pixel_scale = max(1.0, round(u_screen_res.y / 1080.0));
    float margin = floor(min(u_screen_res.x, u_screen_res.y) * 0.028);
    vec2 block_size = vec2(float(EASTER_EGG_WATERMARK_WIDTH), float(EASTER_EGG_WATERMARK_HEIGHT)) * pixel_scale;
    vec2 block_origin = floor(vec2(u_screen_res.x - margin - block_size.x, margin));
    vec2 local = (frag_coord - block_origin) / pixel_scale;
    if (local.x < -1.0 || local.x > 243.0 || local.y < -3.0 || local.y > 96.0) {
        return color;
    }

    ivec2 cell = ivec2(floor(local));
    vec4 content = EasterEggWatermarkTexel(cell);
    vec4 shadow = EasterEggWatermarkTexel(cell + ivec2(-2, 2));
    if (shadow.a > 0.0) {
        color = mix(color, EASTER_EGG_SHADOW, shadow.a * 0.6);
    }
    if (content.a > 0.0) {
        color = mix(color, content.rgb, content.a);
    }
    return color;
}

#endif // INFO_EASTER_EGG

#endif // LIB_POST_EASTER_EGG_GLSL
