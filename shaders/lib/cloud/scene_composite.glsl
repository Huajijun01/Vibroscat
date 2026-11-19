#ifndef LIB_CLOUD_SCENE_COMPOSITE_GLSL
#define LIB_CLOUD_SCENE_COMPOSITE_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/coordinates.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/atmosphere/sky_lut.glsl"
#include "/lib/cloud/cirrus.glsl"
#include "/lib/cloud/composite.glsl"
#include "/lib/cloud/geometry.glsl"
#include "/lib/cloud/signal.glsl"

#if defined(CLOUD_LAYERS_ACTIVE)

// Opaque endpoints and transparent interfaces use radial ray distance in km.
// Sky rays read the cloud history directly; ground rays must prove the shell
// reachable first, mirroring the composite-entry resolve's write gate, so
// the colortex8 fetch happens only where a valid frame can exist.
void SceneCloudLayers(ivec2 tx, vec2 uv, float opaque_depth, float cloud_end_km, bool sky_ray,
#if defined(VOLUMETRIC_CLOUDS)
    out CloudLayer volumetric_layer,
#endif
    out CloudLayer cirrus_layer
) {
    cirrus_layer = EmptyCloudLayer();
#if defined(VOLUMETRIC_CLOUDS)
    volumetric_layer = EmptyCloudLayer();
#endif
    float opaque_end_km = CLOUD_LAYER_NO_DISTANCE;
#if defined(VOLUMETRIC_CLOUDS)
    float volumetric_end_km = cloud_end_km;
#endif
    if (opaque_depth < 1.0) {
        opaque_end_km = length(NDCToView(vec3(uv * 2.0 - 1.0, opaque_depth * 2.0 - 1.0))) * 0.001;
#if defined(VOLUMETRIC_CLOUDS)
        float stored_end_km = unpackHalf2x16(packHalf2x16(vec2(opaque_end_km, 0.0))).x;
        volumetric_end_km = min(volumetric_end_km, stored_end_km);
#endif
    }
    float visible_end_km = min(opaque_end_km, cloud_end_km);
    float lowest_cloud_radius_km = ATM_PLANET_R + CLOUD_BASE_ALTITUDE;
#if !defined(VOLUMETRIC_CLOUDS) && defined(CIRRUS)
    lowest_cloud_radius_km = CIRRUS_BOTTOM_RADIUS_KM;
#endif
    float nearest_cloud_distance_km = max(lowest_cloud_radius_km - AtmosphereCameraRadiusKm(), 0.0);
    if (visible_end_km <= nearest_cloud_distance_km) return;

    vec3 view_dir = normalize(mat3(gbufferModelViewInverse)
        * NDCToView(vec3(uv * 2.0 - 1.0, 1.0)));
    vec3 camera_pos = AtmosphereCameraPosition();
#if defined(VOLUMETRIC_CLOUDS)
    CloudSignal signal = CloudSignal(vec2(0.0), 1.0);
    vec3 surface_pos = vec3(0.0);
    float surface_distance_km = CLOUD_LAYER_NO_DISTANCE;
    bool volume_visible = false;
    bool shell_visible = sky_ray;
    if (!sky_ray) {
        float shell_entry_km;
        float shell_exit_km;
        shell_visible = CloudShellInterval(camera_pos, view_dir, shell_entry_km, shell_exit_km);
        if (shell_visible && length(camera_pos) < ATM_PLANET_R + CLOUD_TOP_ALTITUDE) {
            // entry > 0: the ray rises into the layer rather than skimming beneath it.
            shell_visible = shell_entry_km > 0.0;
        }
        if (shell_visible) {
            shell_visible = min(shell_exit_km, volumetric_end_km) > shell_entry_km + 1.0e-5;
        }
    }
    if (shell_visible) {
        CloudFrame frame = DecodeCloudFrame(texelFetch(colortex8, tx, 0));
        // The composite-entry resolve marks shell misses invalid; final scene
        // endpoints still clip the accepted frame.
        volume_visible = frame.distance_km > 0.0 && frame.distance_km <= volumetric_end_km;
        if (volume_visible) {
            frame.signal.transmittance = smoothstep(0.001, 0.999, frame.signal.transmittance);
            signal = frame.signal;
            surface_pos = camera_pos + view_dir * frame.distance_km;
            surface_distance_km = frame.distance_km;
        }
    }
#endif
#ifdef CIRRUS
#if defined(VOLUMETRIC_CLOUDS)
    if (!volume_visible)
#endif
    {
        float cirrus_near_km;
        float cirrus_far_km;
        if (!RayIntersectSphere(camera_pos, view_dir, CIRRUS_RADIUS_KM, cirrus_near_km, cirrus_far_km)) return;
        float cirrus_entry_km = cirrus_near_km > 0.0 ? cirrus_near_km : cirrus_far_km;
        if (cirrus_entry_km <= 0.0 || cirrus_entry_km > visible_end_km) return;
    }
#elif defined(VOLUMETRIC_CLOUDS)
    if (signal.transmittance >= 0.99999) return;
#endif
    vec3 clear_sky = SampleClearSkyInscatterLod0(view_dir);
    vec4 view_transmittance = vec4(1.0);
    bool view_transmittance_cached = false;
    BuildCloudLayers(view_dir, clear_sky,
#if defined(VOLUMETRIC_CLOUDS)
        signal, surface_pos, surface_distance_km,
#endif
        visible_end_km, cirrus_layer,
#if defined(VOLUMETRIC_CLOUDS)
        volumetric_layer,
#endif
        view_transmittance, view_transmittance_cached);
}

void SplitSceneCloudLayers(
#if defined(VOLUMETRIC_CLOUDS)
    CloudLayer volumetric_layer,
#endif
    CloudLayer cirrus_layer, float interface_km, out CloudLayer foreground, out CloudLayer background
) {
#if defined(VOLUMETRIC_CLOUDS)
    CloudLayer near_layer = volumetric_layer.distance_km < cirrus_layer.distance_km
        ? volumetric_layer : cirrus_layer;
    CloudLayer far_layer = volumetric_layer.distance_km < cirrus_layer.distance_km
        ? cirrus_layer : volumetric_layer;
    foreground = EmptyCloudLayer();
    background = EmptyCloudLayer();
    if (near_layer.distance_km <= interface_km) foreground = near_layer;
    else background = near_layer;
    if (far_layer.distance_km <= interface_km) foreground = CloudLayerOver(foreground, far_layer);
    else background = CloudLayerOver(background, far_layer);
#else
    foreground = EmptyCloudLayer();
    background = EmptyCloudLayer();
    if (cirrus_layer.distance_km <= interface_km) foreground = cirrus_layer;
    else background = cirrus_layer;
#endif
}

#endif // defined(CLOUD_LAYERS_ACTIVE)

#endif // LIB_CLOUD_SCENE_COMPOSITE_GLSL
