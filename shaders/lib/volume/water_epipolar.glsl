#ifndef LIB_VOLUME_WATER_EPIPOLAR_GLSL
#define LIB_VOLUME_WATER_EPIPOLAR_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/sky_light_data.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/coordinates.glsl"
#include "/lib/color/spaces.glsl"
#include "/lib/scattering/phase.glsl"
#include "/lib/volume/epipolar_core.glsl"
#include "/lib/water/caustic_coordinates.glsl"
#include "/lib/water/fog.glsl"

// R8 stores linear irradiance / 2 so trilinear filtering preserves light.
const float GODRAY_CAUSTIC_IRRADIANCE_SCALE = 2.0;

// Additive authored radiance, separate from the analytic water medium; no second
// attenuation is applied to scene color.
vec3 WaterRadiance(vec3 start_world, vec3 direction_world, float distance_m, float ray_jitter) {
    if (u_water_sun_height <= 0.0 || u_water_skylight <= 0.0) return vec3(0.0);

    float length_m = min(distance_m, WATER_GODRAYS_DISTANCE_M);
    vec3 ray_delta = direction_world * length_m;
    vec3 start_absolute_pos = start_world + cameraPosition;
    // No refraction. This projection has zero derivative along worldSunDir.
    vec2 entry_xz = start_absolute_pos.xz + u_sun_slope * (CAUSTIC_PLANE_Y - start_absolute_pos.y);
    vec2 source_uv = GODRAY_CAUSTIC_ABSOLUTE_TO_UV * (entry_xz - u_caustic_advection);
    vec2 source_delta = GODRAY_CAUSTIC_ABSOLUTE_TO_UV * (ray_delta.xz - u_sun_slope * ray_delta.y);

    vec3 shadow_start = ProjectToShadowClip(start_world);
    vec3 shadow_end = ProjectToShadowClip(start_world + ray_delta);
    // Hoisted: backend placement cliff on this SSBO read near the loop epilogue
    // (same rule as gtao.glsl's sky_l2_blocked).
    vec3 incident = (LINEAR_REC2020_TO_REC709 * ground_light.rgb) * u_water_ambient_transmittance;
    float inv_steps = 1.0 / float(WATER_GODRAYS_STEPS);
    vec3 transmittance = vec3(1.0);
    vec3 integral = vec3(0.0);
    for (int k = 0; k < WATER_GODRAYS_STEPS; ++k) {
        // STBN jitter breaks coherent integration bands; TAA consumes the frame-varying
        // sequence, with TAA off STBNFrame pins it to a spatial pattern.
        float a = float(k) * inv_steps;
        float b = float(k + 1) * inv_steps;
        float u = mix(a, b, ray_jitter);
        vec3 next_transmittance = exp(-FAST_WATERFOG_EXTINCTION * (length_m * b));
        vec3 weight = transmittance - next_transmittance;
        float irradiance = textureLod(utex_godray_caustics,
            vec3(source_uv + source_delta * u, u_caustic_source_time), 0.0).r * GODRAY_CAUSTIC_IRRADIANCE_SCALE;
        float source = max(irradiance - 0.9, 0.0) * 4.0;
        float visibility = ShadowVisibility(shadow_start, shadow_end, u);
        integral += weight * (source * visibility);
        transmittance = next_transmittance;
    }
    float phase = PhaseCornetteShanks(dot(direction_world, u_world_sun_dir), 0.35);
    return LINEAR_REC709_TO_REC2020 * (integral * (FAST_WATERFOG_SCATTERING / FAST_WATERFOG_EXTINCTION) * incident
        * (phase * u_water_skylight * u_water_skylight * u_water_sun_height * u_water_wetness_gain * WATER_GODRAYS_STRENGTH));
}

#endif // LIB_VOLUME_WATER_EPIPOLAR_GLSL
