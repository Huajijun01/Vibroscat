#ifndef LIB_CORE_MATH_SCALAR_GLSL
#define LIB_CORE_MATH_SCALAR_GLSL

#define PI 3.14159265358979323846
#define TAU (2.0 * PI)
#define INV_TWO_PI (0.5 / PI)

// R1 low-discrepancy increment (golden-ratio conjugate); 2D analogue is R2Offset in noise.glsl.
const float GOLDEN_RATIO_CONJUGATE = 0.61803398875;


float saturate(float x) { return clamp(x, 0.0, 1.0); }
vec2 saturate(vec2 x) { return clamp(x, 0.0, 1.0); }
vec3 saturate(vec3 x) { return clamp(x, 0.0, 1.0); }
vec4 saturate(vec4 x) { return clamp(x, 0.0, 1.0); }

float LinearRemap(float x, float lo, float hi) { return saturate((x - lo) / (hi - lo)); }

float Max0(float x) { return max(x, 0.0); }
vec2 Max0(vec2 x) { return max(x, 0.0); }
vec3 Max0(vec3 x) { return max(x, 0.0); }
vec4 Max0(vec4 x) { return max(x, 0.0); }

float Min0(float x) { return min(x, 0.0); }
vec2 Min0(vec2 x) { return min(x, 0.0); }
vec3 Min0(vec3 x) { return min(x, 0.0); }
vec4 Min0(vec4 x) { return min(x, 0.0); }

float Pow2(float x) { return x * x; }
vec2 Pow2(vec2 x) { return x * x; }
vec3 Pow2(vec3 x) { return x * x; }
vec4 Pow2(vec4 x) { return x * x; }

float Pow3(float x) { return x * x * x; }
vec2 Pow3(vec2 x) { return x * x * x; }
vec3 Pow3(vec3 x) { return x * x * x; }
vec4 Pow3(vec4 x) { return x * x * x; }

float Pow4(float x) { x = x * x; return x * x; }
vec2 Pow4(vec2 x) { x = x * x; return x * x; }
vec3 Pow4(vec3 x) { x = x * x; return x * x; }
vec4 Pow4(vec4 x) { x = x * x; return x * x; }

float Pow5(float x) { float x2 = x * x; return x2 * x2 * x; }
vec2 Pow5(vec2 x) { vec2 x2 = x * x; return x2 * x2 * x; }
vec3 Pow5(vec3 x) { vec3 x2 = x * x; return x2 * x2 * x; }
vec4 Pow5(vec4 x) { vec4 x2 = x * x; return x2 * x2 * x; }

float FastAdjust(float x, float c) {
    return (c + 1.0) * x / (c * x + 1.0);
}
vec2 FastAdjust(vec2 x, float c) {
    return (c + 1.0) * x / (c * x + 1.0);
}
vec3 FastAdjust(vec3 x, float c) {
    return (c + 1.0) * x / (c * x + 1.0);
}
vec4 FastAdjust(vec4 x, float c) {
    return (c + 1.0) * x / (c * x + 1.0);
}

bool IsFinite(float value) {
    return !isnan(value) && !isinf(value);
}
bool IsFinite(vec2 value) {
    return !any(isnan(value)) && !any(isinf(value));
}
bool IsFinite(vec3 value) {
    return !any(isnan(value)) && !any(isinf(value));
}
bool IsFinite(vec4 value) {
    return !any(isnan(value)) && !any(isinf(value));
}


// atan2(y, x)/pi in (-1, 1]; callers rescale by PI. Max absolute error 4.5e-5 rad vs atan2().
float FastAtan2(vec2 direction) {
    float x = abs(direction.x);
    float u = 2.0 + x * (1.27324 + x * (-0.189431 + (0.08204 - 0.0242564 * x) * x));
    float value = direction.y / u;
    if (direction.x < 0.0) value = (direction.y < 0.0 ? -1.0 : 1.0) - value;
    return value;
}
float FastAtan2(float y, float x) {
    return FastAtan2(vec2(x, y));
}

// sqrt(1 - |x|) times a quadratic fit in |x|, mirrored at x < 0. Max absolute error 6.4e-4 rad vs acos().
float FastAcos(float x) {
    x = clamp(x, -1.0, 1.0);
    float ax = abs(x);
    float polynomial = 1.5707963267948966 + (-0.20491203466059038 + 0.04832927023878897 * ax) * ax;
    float value = polynomial * sqrt(1.0 - ax);
    return x < 0.0 ? PI - value : value;
}
vec2 FastAcos(vec2 x) {
    x = clamp(x, -1.0, 1.0);
    vec2 ax = abs(x);
    vec2 value = (1.5707963267948966 + (-0.20491203466059038 + 0.04832927023878897 * ax) * ax) * sqrt(1.0 - ax);
    return mix(value, PI - value, lessThan(x, vec2(0.0)));
}
vec3 FastAcos(vec3 x) {
    x = clamp(x, -1.0, 1.0);
    vec3 ax = abs(x);
    vec3 value = (1.5707963267948966 + (-0.20491203466059038 + 0.04832927023878897 * ax) * ax) * sqrt(1.0 - ax);
    return mix(value, PI - value, lessThan(x, vec3(0.0)));
}
vec4 FastAcos(vec4 x) {
    x = clamp(x, -1.0, 1.0);
    vec4 ax = abs(x);
    vec4 value = (1.5707963267948966 + (-0.20491203466059038 + 0.04832927023878897 * ax) * ax) * sqrt(1.0 - ax);
    return mix(value, PI - value, lessThan(x, vec4(0.0)));
}

vec2 Rotate2D(vec2 value, vec2 rotation) {
    return vec2(value.x * rotation.x - value.y * rotation.y, value.y * rotation.x + value.x * rotation.y);
}

#endif // LIB_CORE_MATH_SCALAR_GLSL
