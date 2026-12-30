#ifndef LIB_COLOR_TONEMAP_TONEMAP_OPENDRT_STANDARD_FIT_GLSL
#define LIB_COLOR_TONEMAP_TONEMAP_OPENDRT_STANDARD_FIT_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"

#if TONEMAP_MODE == 15

// Standard, 100 nits, bright surround. The input basis includes AP1 to Rec.709.
vec3 TonemapOpenDRTStandardFit(vec3 linear_ap1) {
    const mat3 basis = mat3(
        vec3(1.0119013719, 0.0703445302, 0.1140088299),
        vec3(-0.1607774565, 0.7434771228, 0.0104356778),
        vec3(0.1488760846, 0.1861783469, 0.8755554923));
    vec3 v = basis * linear_ap1 + 0.0050000005;
    float inv_rms = inversesqrt(dot(v, v) * (1.0 / 3.0));
    v *= inv_rms;
    vec2 opponent = vec2(v.g - 0.5 * (v.r + v.b), v.r - v.b);
    float inv_distance = inversesqrt(max(dot(opponent, opponent), 1e-20));
    vec2 hue = opponent * inv_distance;
    float chroma = 1.25 / (inv_distance * (inv_distance + 2.0));
    float chroma2 = chroma * chroma;

    // The hue weights drive both the tone curve and highlight desaturation.
    float red = exp2(-2.4837889671 * hue.x + 4.2654371262 * hue.y);
    float green = exp2(4.4207682610 * hue.x);
    float warm = exp2(-0.3468286991 * hue.x + 4.5984611511 * hue.y);
    float cool = exp2(-0.8616325259 * hue.x - 4.8350725174 * hue.y);
    float hue_bias = dot(vec3(red, green, cool), vec3(0.0771705583, 0.0620143861, 0.0584125780));
    float curve_input = inv_rms * exp2(hue_bias * chroma2 * chroma * inversesqrt(inv_rms + 1.0));
    float log_tone = -1.5090908514 * log2(1.0 + 0.5472815245 * curve_input);
    float tone = exp2(log_tone);
    float headroom = 1.0 - tone;
    float headroom3 = headroom * headroom * headroom;

    float rolloff = 1.0 - exp2(log_tone * (1.0 + headroom * (1.2716093063 + 0.1065362245 * warm + 0.0146610625 * cool)));
    float saturation = pow(max(rolloff, 1e-10), 1.0 - chroma * (0.0177182965 * warm + 0.2190456539));
    saturation *= 1.0 + exp2(-6.9365510941 * chroma2) * (0.3299715817 * headroom3 + tone * (-0.6898335814 - 0.8001994491 * headroom));

    float red_contrast = red * chroma * (headroom + chroma * (2.0 * tone - 1.0)) * (0.0356552303 - 0.0713801384 * headroom3);
    v.gb += red_contrast * v.gb;

    // The three hue corrections sum to zero in the normalized basis.
    float cr = 0.0248150472 * warm * tone * tone - 0.0035807595 * green * cool * headroom;
    float cg = -0.0155817717 * green;
    float cb = -0.0228223708 * cool;
    v += chroma * vec3((cb - cg) * tone, cr - cb * tone, cg * tone - cr);

    const mat3 to_display = mat3(
        vec3(1.7426421675, -0.1839871070, -0.1720276272),
        vec3(-0.4533911772, 1.4830552300, -0.2341247758),
        vec3(-0.2892509903, -0.2990681230, 1.4061524031));
    float light_bias = -0.4002196789 + chroma * dot(vec2(red, green), vec2(-0.0242721792, -0.0305966455));
    float gain = 1.0 + light_bias * (chroma * saturation) * (tone * (1.0 - 0.2674974799 * tone));
    float level = (gain * tone) * (tone / (0.9900581710 * tone + 0.0029406473));
    vec3 ratio = (1.0 - saturation) + saturation * (to_display * v);
    ratio = max(ratio, vec3(0.5201203227, 0.6263369918, 0.5079793930) * ratio + vec3(0.0463377573, 0.0508313216, 0.0469296761));
    return saturate(level * ratio);
}

#endif // TONEMAP_MODE == 15

#endif // LIB_COLOR_TONEMAP_TONEMAP_OPENDRT_STANDARD_FIT_GLSL
