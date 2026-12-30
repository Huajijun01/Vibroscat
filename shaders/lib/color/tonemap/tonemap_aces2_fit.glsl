#ifndef LIB_COLOR_TONEMAP_TONEMAP_ACES2_FIT_GLSL
#define LIB_COLOR_TONEMAP_TONEMAP_ACES2_FIT_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"

#if TONEMAP_MODE == 14

// The 100-nit Rec.709 fit folds scene AP1 to Rec.709 into the cone matrix.
vec3 TonemapACES2Fit(vec3 linear_rgb) {
    const mat3 to_cone = mat3(
        vec3(0.4098154789, 0.1426581221, 0.0065869832),
        vec3(0.4576112649, 0.6868650565, 0.0362905861),
        vec3(0.1325732562, 0.1704768213, 0.9571224307));
    const mat3 to_display = mat3(
        vec3(5.9140089507, -1.1753416664, -0.0063978086),
        vec3(-4.8594718422, 2.4846722168, -0.2366605205),
        vec3(-0.0545371085, -0.3093305504, 1.2430583290));

    vec3 cone = pow(to_cone * linear_rgb, vec3(0.42));
    float a = dot(cone, vec3(0.6557377049, 0.3278688525, 0.0163934426));
    vec3 direction = cone * (1.0 / max(a, 1e-10)) - 1.0;
    float x = -7.9713620395 * direction.g + 0.3302421416 * direction.b;
    float y = 0.2783650236 * direction.g - 1.1273783456 * direction.b;
    float sat = sqrt(x * x + y * y);

    // The neutral curve was fitted up to 128^0.42 in cone space.
    a = min(a, 7.67411);
    float num = a * a * (0.1505080516 + a * (33.9220574781 + a * (32.3020456849 + 74.6675164254 * a)));
    float den = 1.0 + a * (4.7323605021 + a * (27.0415651456 + a * (56.9999705537 + a * (29.9755047936 + 74.5182064556 * a))));
    float mapped = num / den;
    float headroom = 1.0 - mapped;

    // Estimate chroma gain and constrain it against both edges of the display gamut.
    float extent = max(
        max(-1.5926303864 * x - 0.8262419105 * y, 0.6570460796 * x - 0.8623822927 * y),
        max(0.6428103447 * sat + 0.0883355364 * x - 0.2821016610 * y, 1.7276726961 * y - 0.0281721707 * x));
    float base = 0.3049631119
        + mapped * (0.8375150561 - 0.2665043473 * mapped)
        + extent * (0.5648700595 + mapped * (-1.7502667904 + 0.3876345456 * extent));
    float denom = max(base, headroom * (0.5126884580 + 0.4227043688 * extent + 0.1978932917 * mapped));
    float lower = max(max(-2.1408021450 * x - 0.9876279831 * y, 0.7332373857 * x - 0.3587472141 * y), 1.4225929976 * y);
    float peak = max(max(1.0703890324 * x + 0.4796032906 * y, -0.4849212468 * x + 0.0439390056 * y), -1.4093592167 * y);
    float limit = 0.9156262279
        + 0.0357379466 * y
        - 0.1531699896 * sat
        - 0.2018471211 * peak
        + headroom * (-0.6086336374 - 0.2235712260 * y + 0.4764381349 * peak);
    float pressure = max(lower * headroom, peak * mapped * limit);
    float gain = headroom / max(max(denom, pressure), 0.8001276851 * pressure + 0.4144732952 * denom);

    // Compensate lightness for the chroma lost to gamut compression.
    float loss = headroom / denom - gain;
    float slope = (0.6885437369 - mapped - 0.1681743562 * peak + 0.0624582246 * y + 0.0393799543 * sat)
        * min(0.6903321743 * mapped, 3.5016274452 * headroom);
    float lightness = mapped + loss * sat * mapped * slope;
    vec3 dst = lightness + direction * (mapped * gain);
    vec3 linear_cone = dst * dst * (0.1737793 + dst * (2.12342564 + dst * (-3.39284291 + dst * (3.42148833 - 1.32585036 * dst))));
    return saturate(to_display * linear_cone);
}

#endif // TONEMAP_MODE == 14

#endif // LIB_COLOR_TONEMAP_TONEMAP_ACES2_FIT_GLSL
