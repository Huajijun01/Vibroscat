#ifndef LIB_ATMOSPHERE_END_ATMOSPHERE_GLSL
#define LIB_ATMOSPHERE_END_ATMOSPHERE_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/atmosphere/end_frame.glsl"
#include "/lib/atmosphere/illumination.glsl"
#include "/lib/atmosphere/sky_lut.glsl"
#include "/lib/atmosphere/spectral.glsl"
#include "/lib/atmosphere/transmittance.glsl"

const float END_ATMOSPHERE_HEIGHTS = 11.0;
const float END_ATMOSPHERE_ELEVATIONS = 5.0;

float EndHeightLayer(float height_km) {
    return height_km < 51.2 ? log2(height_km * 10.0)
        : 9.0 + log(height_km / 51.2) / log(100.0 / 51.2);
}

float EndLayerHeight(float layer) {
    return layer < 10.0 ? 0.1 * exp2(layer) : 100.0;
}

float EndElevationLayer(float elevation) {
    return clamp((degrees(elevation) - 30.0) / 15.0, 0.0, 4.0);
}

vec4 SampleEndScatteringLayer(vec3 direction, float height_layer, float elevation_layer) {
    float height_km = EndLayerHeight(height_layer);
    float horizon = -acos(ATM_PLANET_R / (ATM_PLANET_R + height_km));
    vec2 uv = SkyLUTUV(direction, vec3(1.0, 0.0, 0.0), horizon);
    uv.x = 0.5 * (uv.x + float(direction.z < 0.0));
    float z = (height_layer + END_ATMOSPHERE_HEIGHTS * elevation_layer + 0.5)
        / (END_ATMOSPHERE_HEIGHTS * END_ATMOSPHERE_ELEVATIONS);
    return textureLod(utex_end_atmosphere, vec3(uv, z), 0.0);
}

vec4 EndSkyScattering(vec3 direction, float height_km, float elevation) {
    float h = EndHeightLayer(height_km);
    float e = EndElevationLayer(elevation);
    float h0 = floor(h);
    float h1 = min(h0 + 1.0, 10.0);
    float e0 = floor(e);
    float e1 = min(e0 + 1.0, 4.0);
    vec4 lower = mix(SampleEndScatteringLayer(direction, h0, e0),
        SampleEndScatteringLayer(direction, h1, e0), fract(h));
    vec4 upper = mix(SampleEndScatteringLayer(direction, h0, e1),
        SampleEndScatteringLayer(direction, h1, e1), fract(h));
    return mix(lower, upper, fract(e));
}

vec3 EndAtmosphereRadiance(vec3 direction, vec3 background) {
    float height_km = EndCameraAltitudeKm();
    float radius_km = ATM_PLANET_R + height_km;
    float horizon = -acos(ATM_PLANET_R / radius_km);
    vec4 transmittance = asin(direction.y) <= horizon ? vec4(0.0)
        : SampleTransmittance(utex_end_transmittance, radius_km, radius_km * radius_km, direction.y);
    vec4 radiance = ReconstructSpectrum(background) * transmittance
        + EndSkyScattering(direction, height_km, EndLightElevation());
    return max(SpectralToLinearSRGBWhiteBalanced(radiance) * ATM_EXPOSURE, vec3(0.0));
}

#endif // LIB_ATMOSPHERE_END_ATMOSPHERE_GLSL
