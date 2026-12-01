// MIT License
//
// AMD FidelityFX LPM 1.20200225. Copyright (c) 2017-2019 Advanced Micro Devices, Inc.
// All rights reserved.
// Upstream: https://github.com/GPUOpen-Effects/FidelityFX-LPM, file ffx-lpm/ffx_lpm.h,
// commit ed6ecd5b8963d2ec24603809b90ecfa00a1c3614.
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

#ifndef LIB_COLOR_TONEMAP_TONEMAP_LPM_GLSL
#define LIB_COLOR_TONEMAP_TONEMAP_LPM_GLSL

#include "/lib/core/math_scalar.glsl"


// AMD FidelityFX LPM (mode 4). This is the LPM_CONFIG_709_709 setup with the
// official sample's look: hdrMax 16, exposure 4 stops, contrast 0,
// shoulderContrast 1, saturation 0 and crosstalk (1, 0.5, 1/32). Working space
// and output are Rec.709, so the pack converts scene Rec.2020 to linear Rec.709
// before the call.
//
// The constants are the float control block produced by the upstream LpmSetup
// for that config. Contrast and saturation both resolve to 1.0, so the
// reference's pow(ratio, saturation) and pow(luma, contrast) are identities.

const float LPM_TONE_BIAS_A = 0.948166847;
const float LPM_TONE_BIAS_B = 0.829329967;
const vec3 LPM_LUMA_T = vec3(0.212639019, 0.715168655, 0.0721923038);
const vec3 LPM_RCP_LUMA_T = vec3(4.70280552, 1.39827156, 13.8518925);
const vec3 LPM_CROSSTALK = vec3(1.0, 0.5, 0.03125);

// Takes linear Rec.709, returns display-linear Rec.709.
vec3 TonemapLPM(vec3 linear_rec709) {
    vec3 color = max(linear_rec709, vec3(0.0));
    float max_rgb = max(color.r, max(color.g, color.b));
    // The reference divides by max RGB; black is its continuous limit.
    if (max_rgb <= 0.0) {
        return vec3(0.0);
    }

    vec3 ratio = color / max_rgb;
    float luma = dot(color, LPM_LUMA_T);
    luma /= luma * LPM_TONE_BIAS_A + LPM_TONE_BIAS_B;

    float luma_ratio = dot(ratio, LPM_LUMA_T);
    vec3 mapped = saturate(ratio * saturate(luma / luma_ratio));

    // Walk back into gamut: spread the clipped luma over the per-channel caps,
    // then top up the last channel.
    vec3 cap = LPM_CROSSTALK * (1.0 - mapped);
    float luma_add = saturate(dot(luma - mapped, LPM_LUMA_T));
    float denom = dot(cap, LPM_LUMA_T);
    // At display white every cap is zero; the reference's 0/0 limit leaves the color unchanged.
    if (denom > 0.0) {
        mapped = saturate(mapped + (luma_add / denom) * cap);
    }
    luma_add = saturate(dot(luma - mapped, LPM_LUMA_T));
    return saturate(mapped + luma_add * LPM_RCP_LUMA_T);
}

#endif // LIB_COLOR_TONEMAP_TONEMAP_LPM_GLSL
