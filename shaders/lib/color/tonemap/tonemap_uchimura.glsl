// Gran Turismo tone curve, Hajime Uchimura: "HDR theory and practice" (2017),
// https://www.desmos.com/calculator/gslcdxvipg. Fixed at published defaults
// P=1, a=1, m=0.22, l=0.4, c=1.33, b=0 (pedestal omitted).

#ifndef LIB_COLOR_TONEMAP_TONEMAP_UCHIMURA_GLSL
#define LIB_COLOR_TONEMAP_TONEMAP_UCHIMURA_GLSL

const float UCHIMURA_PEAK = 1.0;
const float UCHIMURA_CONTRAST = 1.0;
const float UCHIMURA_MID = 0.22;
const float UCHIMURA_LINEAR_LENGTH = 0.4;
const float UCHIMURA_TOE_POWER = 1.33;

// Takes nonnegative linear Rec.709, returns display-linear Rec.709.
vec3 TonemapUchimura(vec3 linear_rec709) {
    float linear_span = (UCHIMURA_PEAK - UCHIMURA_MID) * UCHIMURA_LINEAR_LENGTH / UCHIMURA_CONTRAST;
    float shoulder_input = UCHIMURA_MID + linear_span;
    float shoulder_output = UCHIMURA_MID + UCHIMURA_CONTRAST * linear_span;
    float shoulder_decay = -UCHIMURA_CONTRAST / (UCHIMURA_PEAK - shoulder_output);

    vec3 toe_weight = vec3(1.0) - smoothstep(0.0, UCHIMURA_MID, linear_rec709);
    vec3 shoulder_weight = step(shoulder_input, linear_rec709);
    vec3 linear_weight = vec3(1.0) - toe_weight - shoulder_weight;

    vec3 toe = UCHIMURA_MID * pow(linear_rec709 / UCHIMURA_MID, vec3(UCHIMURA_TOE_POWER));
    vec3 linear_segment = UCHIMURA_MID + UCHIMURA_CONTRAST * (linear_rec709 - UCHIMURA_MID);
    vec3 shoulder = UCHIMURA_PEAK - (UCHIMURA_PEAK - shoulder_output) * exp(shoulder_decay * (linear_rec709 - shoulder_input));
    return toe * toe_weight + linear_segment * linear_weight + shoulder * shoulder_weight;
}

#endif // LIB_COLOR_TONEMAP_TONEMAP_UCHIMURA_GLSL
