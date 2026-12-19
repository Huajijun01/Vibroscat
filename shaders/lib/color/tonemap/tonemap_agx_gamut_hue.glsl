#ifndef LIB_COLOR_TONEMAP_TONEMAP_AGX_GAMUT_HUE_GLSL
#define LIB_COLOR_TONEMAP_TONEMAP_AGX_GAMUT_HUE_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/color/color_conversion.glsl"

// AgX-GamutHue (mode 13), modified from AgX (Troy James Sobotka, https://github.com/sobotka/AgX).
// AgX framework ported from DRT Bench agx_hsv.wgsl
// (GPL-3.0-only, modified; licenses/THIRD_PARTY_NOTICES.md section 1).
// Golden and Punchy look parameter values follow Benjamin Wrensch's Minimal AgX
// Implementation (MIT; licenses/THIRD_PARTY_NOTICES.md section 10).

const float AGX_GAMUT_HUE_COMPRESSION = 0.05;
const float AGX_GAMUT_HUE_MIN_LOG2 = -12.473931188332412333;
const float AGX_GAMUT_HUE_INVERSE_DYNAMIC_RANGE = 0.060606060606060606;
const vec3 AGX_GAMUT_HUE_NEUTRAL_WEIGHTS = vec3(0.2120053547549465, 0.3921825078090138, 0.3958121374360396);

// Oklab lightness proxy cbrt(dot(rgb, W)), fitted over the RGB chromaticity triangle
// with proxy error capped at 0.004.
const vec3 AGX_GAMUT_HUE_LIGHTNESS_WEIGHTS = vec3(0.25238248, 0.65279015, 0.09482737);
const float AGX_GAMUT_HUE_INVERSE_LIGHTNESS_G = 1.5318858623504639;

// Fitted over the full chromaticity grid and both look states; fades hue
// repair toward highlights while lowering Delta L.
const float AGX_GAMUT_HUE_RETENTION_LOW = -0.3734658;
const float AGX_GAMUT_HUE_RETENTION_HIGH = 1.08093117;
const float AGX_GAMUT_HUE_GATE_LOW = 0.001;
const float AGX_GAMUT_HUE_GATE_HIGH = 0.01;
const float AGX_GAMUT_HUE_EPSILON = 1.0e-30;
const float AGX_GAMUT_HUE_GATE_EPSILON = 1.0e-12;

vec3 AgXGamutHueInset(vec3 color) {
    float neutral = dot(color, AGX_GAMUT_HUE_NEUTRAL_WEIGHTS);
    return mix(color, vec3(neutral), AGX_GAMUT_HUE_COMPRESSION);
}

vec3 AgXGamutHueOutset(vec3 color) {
    float neutral = dot(color, AGX_GAMUT_HUE_NEUTRAL_WEIGHTS);
    return (color - AGX_GAMUT_HUE_COMPRESSION * vec3(neutral)) / (1.0 - AGX_GAMUT_HUE_COMPRESSION);
}

float AgXGamutHueCurveComponent(float value) {
    float d = 1.0 + value * (1.708118732458 * value - 2.376336979234);
    float n = value * (0.1600224269525 + value * (0.509368484632 * value - 0.3376091583725));
    return n / d;
}

#if defined(AGX_LOOK_ACTIVE)
vec3 AgXGamutHueLook(vec3 val) {
    vec3 offset = vec3(0.0);
    vec3 slope = vec3(1.0);
    vec3 power = vec3(1.0);
    float saturation = 1.0;

#if AGX_LOOK_PRESET == 1
    slope = vec3(1.0, 0.9, 0.5);
    power = vec3(0.8);
    saturation = 0.8;
#elif AGX_LOOK_PRESET == 2
    power = vec3(1.35);
    saturation = 1.4;
#elif AGX_LOOK_PRESET == 3
    offset = vec3(AGX_LOOK_OFFSET_R, AGX_LOOK_OFFSET_G, AGX_LOOK_OFFSET_B);
    slope = vec3(AGX_LOOK_SLOPE_R, AGX_LOOK_SLOPE_G, AGX_LOOK_SLOPE_B);
    power = vec3(AGX_LOOK_CONTRAST);
    saturation = AGX_LOOK_SATURATION;
#endif // AGX_LOOK_PRESET == 1

    val = pow(max(val * slope + offset, vec3(0.0)), power);
    float luma = Rec709Luminance(val);
    return luma + saturation * (val - luma);
}
#endif // defined(AGX_LOOK_ACTIVE)

// Display-linear Rec.709 in and out; preserves dot(color, AGX_GAMUT_HUE_LIGHTNESS_WEIGHTS)
// while rotating chroma toward the scene hue only as far as the display gamut allows.
vec3 AgXGamutHueRepair(vec3 original_linear, vec3 mapped) {
    float mapped_proxy = dot(mapped, AGX_GAMUT_HUE_LIGHTNESS_WEIGHTS);
    float original_proxy = dot(original_linear, AGX_GAMUT_HUE_LIGHTNESS_WEIGHTS);

    float mapped_u = mapped.b - mapped_proxy;
    float mapped_v = mapped.r - mapped_proxy;
    float original_u = original_linear.b - original_proxy;
    float original_v = original_linear.r - original_proxy;

    float mapped_r2 = mapped_u * mapped_u + mapped_v * mapped_v;
    float original_r2 = original_u * original_u + original_v * original_v;
    float mapped_radius = sqrt(mapped_r2);
    float inverse_original_radius = inversesqrt(max(original_r2, AGX_GAMUT_HUE_EPSILON));
    float original_radius = original_r2 * inverse_original_radius;
    float radius_scale = mapped_radius * inverse_original_radius;

    bool mapped_gate_first = mapped_radius * (original_proxy + AGX_GAMUT_HUE_GATE_EPSILON)
        <= original_radius * (mapped_proxy + AGX_GAMUT_HUE_GATE_EPSILON);
    float gate_radius = mapped_gate_first ? mapped_radius : original_radius;
    float gate_proxy = mapped_gate_first ? mapped_proxy : original_proxy;
    float gate_q = gate_radius / (gate_proxy + gate_radius + AGX_GAMUT_HUE_GATE_EPSILON);
    float gate = smoothstep(AGX_GAMUT_HUE_GATE_LOW, AGX_GAMUT_HUE_GATE_HIGH, gate_q);
    float retention = 1.0 - smoothstep(AGX_GAMUT_HUE_RETENTION_LOW, AGX_GAMUT_HUE_RETENTION_HIGH, mapped_proxy);

    float delta_b = radius_scale * original_u - mapped_u;
    float delta_r = radius_scale * original_v - mapped_v;
    float delta_g = -(AGX_GAMUT_HUE_LIGHTNESS_WEIGHTS.r * delta_r + AGX_GAMUT_HUE_LIGHTNESS_WEIGHTS.b * delta_b)
        * AGX_GAMUT_HUE_INVERSE_LIGHTNESS_G;

    vec3 delta = vec3(delta_r, delta_g, delta_b);
    vec3 abs_delta = abs(delta);
    vec3 bound_numerator = mix(mapped, vec3(1.0) - mapped, step(vec3(0.0), delta))
        + vec3(AGX_GAMUT_HUE_EPSILON);
    vec3 bound = bound_numerator / max(abs_delta, vec3(AGX_GAMUT_HUE_EPSILON));

    float repair = min(gate, min(bound.r, min(bound.g, bound.b)));
    return saturate(mapped + (retention * repair) * delta);
}

vec3 TonemapAGXGamutHue(vec3 linear_rgb) {
    vec3 original = max(linear_rgb, 0.0);

    vec3 working = AgXGamutHueInset(original);
    working = (log2(max(working, 2e-10)) - AGX_GAMUT_HUE_MIN_LOG2) * AGX_GAMUT_HUE_INVERSE_DYNAMIC_RANGE;
    working = saturate(working);

    working = vec3(AgXGamutHueCurveComponent(working.x),
        AgXGamutHueCurveComponent(working.y),
        AgXGamutHueCurveComponent(working.z));

#if defined(AGX_LOOK_ACTIVE)
    working = AgXGamutHueLook(working);
#endif // defined(AGX_LOOK_ACTIVE)

    working = AgXGamutHueOutset(working);
    vec3 mapped = ToLinear(saturate(working));
    return AgXGamutHueRepair(original, mapped);
}

#endif // LIB_COLOR_TONEMAP_TONEMAP_AGX_GAMUT_HUE_GLSL
