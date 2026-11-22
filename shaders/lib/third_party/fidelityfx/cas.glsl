//_____________________________________________________________/\_______________________________________________________________
//==============================================================================================================================
//
//                                 [CAS] FIDELITY FX - CONTRAST ADAPTIVE SHARPENING 1.20190610
//
//==============================================================================================================================
// LICENSE
// =======
// Copyright (c) 2017-2019 Advanced Micro Devices, Inc. All rights reserved.
// -------
// Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation
// files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy,
// modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the
// Software is furnished to do so, subject to the following conditions:
// -------
// The above copyright notice and this permission notice shall be included in all copies or substantial portions of the
// Software.
// -------
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE
// WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.  IN NO EVENT SHALL THE AUTHORS OR
// COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE,
// ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
//------------------------------------------------------------------------------------------------------------------------------
//
// Stripped-down sharpen-only GLSL adaptation of AMD FidelityFX CAS (MIT):
// https://github.com/GPUOpen-Effects/FidelityFX-CAS
// Applied post-tonemap in a fullscreen quad (no scaling).
//
#ifndef VIBROSCAT_FIDELITYFX_CAS_GLSL
#define VIBROSCAT_FIDELITYFX_CAS_GLSL

// The luma taps run on display-linear Rec.709 color (Rec709Luminance from color/spaces.glsl).
#include "/lib/core/math_scalar.glsl"
#include "/lib/color/spaces.glsl"

vec3 CASSharpen(sampler2D source, vec2 uv, vec2 pixel_size, float sharpness) {
    vec3 center = textureLod(source, uv, 0.0).rgb;
    vec3 north = textureLod(source, uv + vec2(0.0, -pixel_size.y), 0.0).rgb;
    vec3 south = textureLod(source, uv + vec2(0.0, pixel_size.y), 0.0).rgb;
    vec3 west = textureLod(source, uv + vec2(-pixel_size.x, 0.0), 0.0).rgb;
    vec3 east = textureLod(source, uv + vec2(pixel_size.x, 0.0), 0.0).rgb;

    float center_luma = Rec709Luminance(center);
    float north_luma = Rec709Luminance(north);
    float south_luma = Rec709Luminance(south);
    float west_luma = Rec709Luminance(west);
    float east_luma = Rec709Luminance(east);
    float min_luma = min(min(min(center_luma, north_luma), min(south_luma, west_luma)), east_luma);
    float max_luma = max(max(max(center_luma, north_luma), max(south_luma, west_luma)), east_luma);
    float amplitude = sqrt(saturate(min(min_luma, 1.0 - max_luma) / max(max_luma, 1.0e-6)));
    float weight = amplitude * sharpness;
    vec3 sharpened = center * (1.0 + 4.0 * weight) - (north + south + west + east) * weight;
    vec3 minimum = min(min(min(north, south), min(west, east)), center);
    vec3 maximum = max(max(max(north, south), max(west, east)), center);
    return clamp(sharpened, minimum, maximum);
}

#endif // VIBROSCAT_FIDELITYFX_CAS_GLSL
