#ifndef LIB_CLOUD_COMPOSITE_GLSL
#define LIB_CLOUD_COMPOSITE_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/atmosphere/illumination.glsl"
#include "/lib/atmosphere/phase.glsl"
#include "/lib/cloud/lighting.glsl"

const float CLOUD_AIR_SCALE_HEIGHT_KM = 2.54488807;
const float CLOUD_AIR_INV_H_LOG2 = 1.44269504 / CLOUD_AIR_SCALE_HEIGHT_KM;
const float CLOUD_AIR_CHAPMAN_SCALE_KM = sqrt(2.0 * ATM_PLANET_R * CLOUD_AIR_SCALE_HEIGHT_KM);
const vec3 CLOUD_AIR_EXTINCTION_KM_INV = vec3(0.05167819, 0.06770945, 0.11085885);

float ChapmanTail(float axis_km, float altitude_km) {
    float x = abs(axis_km) / CLOUD_AIR_CHAPMAN_SCALE_KM;
    return exp2(-altitude_km * CLOUD_AIR_INV_H_LOG2)
        / (x + sqrt(x * x + 1.27323954));
}

vec3 ChapmanCloudTransmittance(float camera_axis, float camera_altitude_km, float camera_tail,
    float distance_km, float surface_altitude_km
) {
    float surface_axis = camera_axis + distance_km;
    float surface_tail = ChapmanTail(surface_axis, surface_altitude_km);
    float column = abs(camera_tail - surface_tail);
    if (camera_axis < 0.0 && surface_axis > 0.0) {
        float tangent_altitude = max(camera_altitude_km
            - camera_axis * camera_axis / (2.0 * ATM_PLANET_R), 0.0);
        column = 1.77245385 * exp2(-tangent_altitude * CLOUD_AIR_INV_H_LOG2)
            - camera_tail - surface_tail;
    }
    // The Chapman tail shape is dimensionless; the scale length converts it to kilometers.
    column *= CLOUD_AIR_CHAPMAN_SCALE_KM;
    return exp2(-max(column, 0.0) * (CLOUD_AIR_EXTINCTION_KM_INV * 1.44269504));
}

// Cirrus deck sampled once at the thin shell's crossing; returned radiance excludes the sky background.
const float CIRRUS_HEIGHT_KM = 7.0;
const float CIRRUS_RADIUS_KM = ATM_PLANET_R + CIRRUS_HEIGHT_KM;
const float CIRRUS_LAYER_THICKNESS_KM = 1.0;
// Grazing clamp (sin of ~3.4 degrees) for rays skimming the slab.
const float CIRRUS_GRAZING_MIN_MU = 0.06;
const float CIRRUS_BOTTOM_RADIUS_KM = CIRRUS_RADIUS_KM - 0.5 * CIRRUS_LAYER_THICKNESS_KM;
const float CIRRUS_TILE_SIZE_KM = 24.0;
const int CIRRUS_TILE_SIZE_M = 24000;
// The body stores sqrt(tau_vertical / 2), not a second scattering gain.
const float CIRRUS_OPTICAL_DEPTH_SCALE = 1.0;
// The multiple-scatter reference spans half of the layer's thickness.
const float CIRRUS_MS_REFERENCE_LENGTH_KM = 0.5;
const float CIRRUS_MS_SAT_ALBEDO = 0.999;
// View-dependent clear-sky fill: the shared default 8.0 gives 0.56 of the input sky before opacity integration.
const float CIRRUS_SKY_LIGHT_WEIGHT = 0.07;
const vec3 CIRRUS_MIE_PHASE_G = vec3(0.92, 0.3, 0.2);
const vec3 CIRRUS_MIE_PHASE_WEIGHT = vec3(0.1, 0.7, 0.2);

#ifdef CIRRUS
float SampleCirrusOpticalDepth(vec3 sample_pos_km) {
    vec2 density_xz_km = sample_pos_km.xz + cameraPosition.xz * 0.001
        + vec2(frameTimeCounter * CIRRUS_WIND_SPEED, 0.0);
    vec2 uv = density_xz_km.yx / CIRRUS_TILE_SIZE_KM;
    float encoded = textureLod(utex_cirrus_body, uv, 0.0).r;
    if (encoded < 0.001) return 0.0;

    // The static R8 noise's baked mean is 0.49894876.
    vec2 q = fract(uv);
    vec2 bend = q * (1.0 - q);
    bend *= bend;
    float phase = uv.y + 0.125 * uv.x + dot(bend, vec2(0.28, 0.18));
    float strand = textureLod(utex_cirrus_noise,
        vec2(uv.x + 0.317, 16.0 * phase + 0.231) * 3.0, 0.0).r - 0.49894876;
    float body = encoded * encoded;
    return CIRRUS_OPTICAL_DEPTH_SCALE * body
        * (1.0 + (1.0 - 0.6 * body) * strand);
}
#endif

// Returns source radiance; extinction is integrated by RenderCirrusLayer.
vec3 EvaluateCirrusLighting(vec3 sample_pos_km, vec3 view_dir, float tau_vertical,
    vec3 sky_color
) {
    float sample_r_km = length(sample_pos_km);
    float sample_r_squared = sample_r_km * sample_r_km;
    float sun_mu = dot(sample_pos_km, u_world_sun_dir) / sample_r_km;
    float sun_cos = clamp(dot(view_dir, u_world_sun_dir), -1.0, 1.0);
    float reference_optical_depth = tau_vertical
        * (CIRRUS_MS_REFERENCE_LENGTH_KM / CIRRUS_LAYER_THICKNESS_KM);
    float isotropic_orders = CIRRUS_MS_ISOTROPIC * PHASE_ISOTROPIC
        * CloudIsotropicSeries(reference_optical_depth, CIRRUS_MS_SAT_ALBEDO);
    vec3 source_radiance = vec3(0.0);
    if (!PlanetHorizonOccluded(sample_pos_km, sample_r_squared,
            u_world_sun_dir, ATM_PLANET_R2)) {
        vec3 sun_color = AtmosphereDirectIrradianceAt(sample_r_km, sample_r_squared, sun_mu, ATM_SOLAR);
        source_radiance += sun_color
            * (PhaseHenyeyGreensteinTripleLobe(sun_cos, CIRRUS_MIE_PHASE_G, CIRRUS_MIE_PHASE_WEIGHT)
                + isotropic_orders);
    }
    // Moon lookup stays after the sun branch: the driver merges mirrored LUT lookups incorrectly.
    if (!PlanetHorizonOccluded(sample_pos_km, sample_r_squared,
            -u_world_sun_dir, ATM_PLANET_R2)) {
        vec3 moon_color = AtmosphereDirectIrradianceAt(sample_r_km, sample_r_squared, -sun_mu, ATM_MOON_IRR);
        source_radiance += moon_color
            * (PhaseHenyeyGreensteinTripleLobe(-sun_cos, CIRRUS_MIE_PHASE_G, CIRRUS_MIE_PHASE_WEIGHT)
                + isotropic_orders);
    }
    if (CLOUD_SKY_LIGHT_STRENGTH > 0.0) {
        // Both consumers pass the clear sky before stars, discs or clouds.
        source_radiance += sky_color
            * (CLOUD_SKY_LIGHT_STRENGTH * CIRRUS_SKY_LIGHT_WEIGHT);
    }
    return source_radiance;
}

#ifdef CIRRUS
void RenderCirrusLayer(vec3 view_dir, vec3 sky_color, out vec3 radiance,
        out float transmittance, out float entry_km) {
    radiance = vec3(0.0);
    transmittance = 1.0;
    entry_km = 1.0e9;
    // Scalar camera-pin form of the sphere solves: the origin terms collapse to
    // r * view_dir.y and r * r, bit-identical to the vector dot products.
    float camera_radius_km = AtmosphereCameraRadiusKm();
    float camera_r2 = camera_radius_km * camera_radius_km;
    float b = camera_radius_km * view_dir.y;
    float shell_c = camera_r2 - CIRRUS_RADIUS_KM * CIRRUS_RADIUS_KM;
    float shell_discriminant = b * b - shell_c;
    if (shell_discriminant <= 0.0) return;
    float shell_root = sqrt(shell_discriminant);
    float t_near = -b - shell_root;
    float t_far = -b + shell_root;
    entry_km = t_near > 0.0 ? t_near : t_far;
    if (entry_km <= 0.0) return;

    if (view_dir.y < 0.0) {
        float ground_c = camera_r2 - ATM_PLANET_R2;
        float ground_discriminant = b * b - ground_c;
        if (ground_discriminant > 0.0) {
            float ground_near_km = -b - sqrt(ground_discriminant);
            if (ground_near_km > 0.0 && ground_near_km <= entry_km) return;
        }
    }

    vec3 sample_pos_km = AtmosphereCameraPosition() + view_dir * entry_km;
    float tau_vertical = SampleCirrusOpticalDepth(sample_pos_km);
    if (tau_vertical <= 0.0) return;

    // view_mu is |dot(view, shell normal)| for a sphere chord: (t_far - t_near) / (2R).
    float view_mu = (t_far - t_near) * (0.5 / CIRRUS_RADIUS_KM);
    float view_path_km = min(entry_km,
        CIRRUS_LAYER_THICKNESS_KM / max(view_mu, CIRRUS_GRAZING_MIN_MU));
    float tau_view = tau_vertical * (view_path_km / CIRRUS_LAYER_THICKNESS_KM);
    float segment_transmittance = exp(-tau_view);
    // Series form avoids cancellation in 1-exp(-tau) on thin edges (relative error < 5e-8).
    float opacity = tau_view < 0.01
        ? tau_view * (1.0 - tau_view * (0.5 - tau_view * (1.0 / 6.0)))
        : 1.0 - segment_transmittance;
    radiance = EvaluateCirrusLighting(sample_pos_km, view_dir, tau_vertical, sky_color)
        * opacity;
    transmittance = segment_transmittance;
}
#endif // CIRRUS

// The screen pass and the skybox bake share this entry. background_sky is the
// clear sky before any layer; transmittance is the product of layer values.
vec3 ComposeCloudLayers(vec3 background_sky, vec3 view_dir, vec3 volumetric_signal,
    float volumetric_entry_km, out float transmittance
) {
    vec3 cloud_radiance = vec3(0.0);
    float cloud_transmittance = 1.0;

    float camera_altitude_km = AtmosphereCameraAltitudeKm();
    float camera_axis_km = AtmosphereCameraRadiusKm() * view_dir.y;
    float camera_tail = ChapmanTail(camera_axis_km, camera_altitude_km);

#if defined(VOLUMETRIC_CLOUDS) && defined(CIRRUS)
    float volumetric_transmittance = volumetric_signal.z;
    if (AtmosphereCameraRadiusKm() < CIRRUS_BOTTOM_RADIUS_KM) {
        if (volumetric_transmittance < 254.0 / 255.0) {
            vec3 entry_position_km = AtmosphereCameraPosition() + view_dir * volumetric_entry_km;
            float entry_r_km = length(entry_position_km);
            vec3 volumetric_scattering = RelightClouds(volumetric_signal.xy, entry_position_km);
            vec3 fade = ChapmanCloudTransmittance(camera_axis_km, camera_altitude_km,
                camera_tail, volumetric_entry_km, entry_r_km - ATM_PLANET_R);
            cloud_radiance = fade * volumetric_scattering
                + (1.0 - fade) * ((1.0 - volumetric_transmittance) * background_sky);
            cloud_transmittance = volumetric_transmittance;
        }
        if (volumetric_transmittance > 1.0 / 255.0) {
            vec3 cirrus_radiance;
            float cirrus_transmittance;
            float cirrus_entry_km;
            RenderCirrusLayer(view_dir, background_sky, cirrus_radiance,
                cirrus_transmittance, cirrus_entry_km);
            if (cirrus_transmittance < 1.0) {
                vec3 fade = ChapmanCloudTransmittance(camera_axis_km, camera_altitude_km,
                    camera_tail, cirrus_entry_km, CIRRUS_HEIGHT_KM);
                vec3 cirrus_scattering = fade * cirrus_radiance
                    + (1.0 - fade) * ((1.0 - cirrus_transmittance) * background_sky);
                cloud_radiance += cloud_transmittance * cirrus_scattering;
                cloud_transmittance *= cirrus_transmittance;
            }
        }
    } else {
        vec3 cirrus_radiance;
        float cirrus_transmittance;
        float cirrus_entry_km;
        RenderCirrusLayer(view_dir, background_sky, cirrus_radiance,
            cirrus_transmittance, cirrus_entry_km);
        if (cirrus_transmittance < 1.0) {
            vec3 fade = ChapmanCloudTransmittance(camera_axis_km, camera_altitude_km,
                camera_tail, cirrus_entry_km, CIRRUS_HEIGHT_KM);
            cloud_radiance = fade * cirrus_radiance
                + (1.0 - fade) * ((1.0 - cirrus_transmittance) * background_sky);
            cloud_transmittance = cirrus_transmittance;
        }
        vec3 entry_position_km = AtmosphereCameraPosition() + view_dir * volumetric_entry_km;
        float entry_r_km = length(entry_position_km);
        vec3 volumetric_scattering = RelightClouds(volumetric_signal.xy, entry_position_km);
        vec3 fade = ChapmanCloudTransmittance(camera_axis_km, camera_altitude_km,
            camera_tail, volumetric_entry_km, entry_r_km - ATM_PLANET_R);
        vec3 volumetric_layer = fade * volumetric_scattering
            + (1.0 - fade) * ((1.0 - volumetric_transmittance) * background_sky);
        cloud_radiance += cloud_transmittance * volumetric_layer;
        cloud_transmittance *= volumetric_transmittance;
    }
#elif defined(VOLUMETRIC_CLOUDS)
    float volumetric_transmittance = volumetric_signal.z;
    vec3 entry_position_km = AtmosphereCameraPosition() + view_dir * volumetric_entry_km;
    float entry_r_km = length(entry_position_km);
    vec3 volumetric_scattering = RelightClouds(volumetric_signal.xy, entry_position_km);
    vec3 fade = ChapmanCloudTransmittance(camera_axis_km, camera_altitude_km,
        camera_tail, volumetric_entry_km, entry_r_km - ATM_PLANET_R);
    cloud_radiance = fade * volumetric_scattering
        + (1.0 - fade) * ((1.0 - volumetric_transmittance) * background_sky);
    cloud_transmittance = volumetric_transmittance;
#elif defined(CIRRUS)
    vec3 cirrus_radiance;
    float cirrus_transmittance;
    float cirrus_entry_km;
    RenderCirrusLayer(view_dir, background_sky, cirrus_radiance,
        cirrus_transmittance, cirrus_entry_km);
    if (cirrus_transmittance < 1.0) {
        vec3 fade = ChapmanCloudTransmittance(camera_axis_km, camera_altitude_km,
            camera_tail, cirrus_entry_km, CIRRUS_HEIGHT_KM);
        cloud_radiance = fade * cirrus_radiance
            + (1.0 - fade) * ((1.0 - cirrus_transmittance) * background_sky);
        cloud_transmittance = cirrus_transmittance;
    }
#endif

    transmittance = cloud_transmittance;
    return cloud_radiance + cloud_transmittance * background_sky;
}

#endif // LIB_CLOUD_COMPOSITE_GLSL
