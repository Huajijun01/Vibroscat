#ifndef LIB_CORE_CATMULL_ROM_GLSL
#define LIB_CORE_CATMULL_ROM_GLSL

// Fast 5-tap Catmull-Rom bicubic; sharpness 0.5 is typical. The optional bounds clamp
// lets cropped scene inputs reuse the filter.
vec4 FastCatmullRom5Tap(sampler2D tex, vec2 uv, vec2 texel_size, float sharpness, vec2 uv_min, vec2 uv_max) {
    vec2 res = 1.0 / texel_size;
    vec2 texel = uv * res;
    vec2 center = floor(texel - 0.5) + 0.5;
    vec2 f = texel - center;
    vec2 f2 = f * f;
    vec2 f3 = f * f2;

    vec2 w0 = -sharpness * f3 + 2.0 * sharpness * f2 - sharpness * f;
    vec2 w2 = (-2.0 + sharpness) * f3 + (3.0 - 2.0 * sharpness) * f2 + sharpness * f;
    vec2 w3 = sharpness * f3 - sharpness * f2;

    // h0 merges w1+w2; their cubic terms cancel exactly, so altering it breaks the weights.
    vec2 h0 = 1.0 + sharpness * f * (1.0 - f);
    vec2 p0 = (center + w2 / h0) * texel_size;
    vec2 p1 = (center - 1.0) * texel_size;
    vec2 p2 = (center + 2.0) * texel_size;

    vec4 col = vec4(0.0);
    float weight;
    weight = h0.x * w0.y;
    float weight_sum = weight;
    col += textureLod(tex, clamp(vec2(p0.x, p1.y), uv_min, uv_max), 0.0) * weight;
    weight = w0.x * h0.y;
    weight_sum += weight;
    col += textureLod(tex, clamp(vec2(p1.x, p0.y), uv_min, uv_max), 0.0) * weight;
    weight = h0.x * h0.y;
    weight_sum += weight;
    col += textureLod(tex, clamp(p0, uv_min, uv_max), 0.0) * weight;
    weight = w3.x * h0.y;
    weight_sum += weight;
    col += textureLod(tex, clamp(vec2(p2.x, p0.y), uv_min, uv_max), 0.0) * weight;
    weight = h0.x * w3.y;
    weight_sum += weight;
    col += textureLod(tex, clamp(vec2(p0.x, p2.y), uv_min, uv_max), 0.0) * weight;
    return col / weight_sum;
}

// No uv bounds: taps outside the texture follow the sampler's wrap mode.
vec4 FastCatmullRom5Tap(sampler2D tex, vec2 uv, vec2 texel_size, float sharpness) {
    return FastCatmullRom5Tap(tex, uv, texel_size, sharpness, vec2(-1.0e30), vec2(1.0e30));
}

#endif // LIB_CORE_CATMULL_ROM_GLSL
