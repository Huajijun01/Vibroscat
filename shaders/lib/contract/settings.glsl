#ifndef LIB_CONTRACT_SETTINGS_GLSL
#define LIB_CONTRACT_SETTINGS_GLSL

#define TAA
//#define TAAU
#define TAAU_RENDER_SCALE 0.75 // [0.50 0.59 0.67 0.75 0.85]

#if !defined(VOXY_CONFIG_ONLY)

// Toggles are bare defines, sliders carry `// [values] description`; Iris
// recognizes toggles through the registration block at the end of this file.

// 1. SKY - atmosphere and celestial

// Below-surface dip depth (km); internal constant, not exposed as an option.
#define ATM_HORIZON_DIP_SCALE 8.0

// Linear gain after the LogLuv32 decode (celestial.glsl).
#define STAR_MAP_INTENSITY 1.0 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0] night star brightness
// Artistic grade applied before the transmittance and night fades (celestial.glsl).
#define STAR_MAP_CONTRAST 1.5 // [0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 2.0 2.5] star map contrast exponent
#define STAR_MAP_BRIGHT_BOOST 1.0 // [0.0 1.0 2.0 3.0 4.0 5.0 6.0 7.0 8.0] luminance-keyed bright star gain
#define STAR_MAP_BICUBIC

// Disc radii (radians), shared by the sky renderer and the GGX area light so
// the specular glint matches the visible sky.
const float SUN_DISC_RADIUS  = 0.005;   // ~0.267 deg
const float SUN_GLOW_RADIUS  = 0.03;    // ~1.0 deg soft falloff
const float MOON_DISC_RADIUS = 0.00436; // ~0.25 deg
const float MOON_GLOW_RADIUS = 0.012;

#define END_SKY_INTENSITY 12.0 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0 4.0 6.0 8.0 10.0 12.0 16.0 24.0] End panorama radiance gain.
#define END_SKY_DRIFT_SPEED 0.7 // [0.0 0.05 0.1 0.2 0.3 0.5 0.7 1.0 2.0] End panorama drift speed (deg/s) around the fixed light axis.

// 2. CLOUDS - Cloud layers (volumetric + cirrus)

#define VOLUMETRIC_CLOUDS
//#define CLOUD_SHADOWS // Single-lookup cloud shadows on direct sunlight, air-camera water fog and its RSM bounce.
#define CIRRUS // Independent of the volumetric layer.
#define CIRRUS_WIND_SPEED 0.01 // [0.0 0.005 0.01 0.015 0.02 0.03 0.04 0.06 0.08 0.1] Cirrus drift speed (km/s); moves the body and strands together.
#define CLOUD_VIEW_MIN_STEPS 12 // [8 12 16 20 24 32 40 48 56 64 96 128] Minimum cloud steps for short view rays; higher values stabilize near silhouettes at higher cost.
#define CLOUD_VIEW_MAX_STEPS 36 // [24 32 36 40 48 64 80 96 112 128 160 192 256] Maximum cloud steps for long view rays; controls horizon quality and cost.
#define CLOUD_LIGHT_STEPS 6 // [3 4 5 6 8] Light-direction steps per cloud sample; affects self-shadow quality and primary lighting cost.
//#define CLOUD_LIGHT_FINE_EROSION // Light-path cloud density samples the fine erosion texture instead of the mean erosion profile.
#define CLOUD_LIGHT_START_OFFSET_KM 0.0 // [0.0 0.025 0.05 0.075 0.1 0.15 0.2 0.3 0.4 0.5] Distance skipped toward the light before cloud self-shadow integration (km).
#define CLOUD_BASE_ALTITUDE 1.4 // [0.8 1.0 1.2 1.4 1.6 1.8 2.0] Cloud base altitude above terrain (km).
#define CLOUD_THICKNESS_KM 1.0 // [0.6 0.8 1.0 1.2 1.3 1.4 1.5 1.6 1.8 2.0] Cloud layer vertical thickness (km).
#define CLOUD_TOP_ALTITUDE (CLOUD_BASE_ALTITUDE + CLOUD_THICKNESS_KM)
#define CLOUD_COVERAGE 0.45 // [0.4 0.45 0.5 0.55 0.6 0.65 0.7 0.8] Weather-map coverage bar; higher = a wider cloud footprint. Rain still pushes coverage to full overcast.
#define CLOUD_DISTRIBUTION_SCALE_KM 56.0 // [48.0 50.0 56.0 64.0 70.0 80.0 96.0 128.0 160.0 192.0 240.0 280.0] Horizontal repeat period of the cloud banks (km).
#define CLOUD_WIND_SPEED 0.01 // [0.0 0.005 0.01 0.015 0.02 0.03 0.04 0.06 0.08 0.1] Cloud wind speed (km/s); distribution drifts with wind, higher = faster motion.
#define CLOUD_FINE_EROSION_SCALE 1.0 // [1.0 1.2 1.5 2.0 3.0 4.0 5.0 6.0 8.0] Fine erosion texture repeats per kilometer.
#define CLOUD_FINE_EROSION_STRENGTH 1.0 // [0.25 0.5 0.6 0.7 0.8 1.0 1.3 1.5] Scales local erosion and its light-path mean.
#define CLOUD_ALPHA_EXTINCTION_SRGB_GRAY 125.0 // [25.0 35.0 50.0 65.0 80.0 100.0 125.0 150.0] Extinction of a fully dense sample (km^-1); higher = denser, more opaque clouds.
#define CLOUD_LIGHT_MAX_DISTANCE_KM 4.0 // [1.0 1.5 2.0 3.0 4.0 6.0 8.0] Maximum light-direction optical depth trace distance (km).
#define CLOUD_PHASE_FORWARD_G 0.98 // [0.65 0.75 0.8 0.85 0.9 0.95 0.97 0.98 0.985 0.99] Forward HG eccentricity of the cloud phase.
#define CLOUD_PHASE_BACKWARD_G 0.65 // [0.15 0.2 0.25 0.3 0.35 0.4 0.5 0.6 0.65 0.7 0.75] Backward HG eccentricity magnitude of the cloud phase.
#define CLOUD_PHASE_KN_WEIGHT 0.12 // [0.0 0.05 0.08 0.12 0.16 0.2 0.3 0.4 0.5 0.75 1.0] Normalized Klein-Nishina lobe weight in the cloud phase.
#define CLOUD_MS_FORWARD_STRENGTH 1.0 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0] Strength of the two broad forward scattering lobes.
#define CLOUD_MS_FMS_SCALE_KM 0.5 // [0.0 0.01 0.02 0.05 0.08 0.1 0.15 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0] Length scale (km) for local multiple-scattering buildup.
#define CLOUD_MS_ALBEDO 0.99 // [0.5 0.6 0.7 0.8 0.85 0.9 0.92 0.95 0.97 0.98 0.99] Single-scattering albedo used by the cloud geometric series.
#define CLOUD_MS_ISOTROPIC 0.2 // [0.0 0.1 0.15 0.2 0.25 0.3 0.5 0.6 0.75 1.0 1.25 1.5 2.0] Diffuse multiple scattering inside thick clouds.
#define CLOUD_AMBIENT_STRENGTH 1.0 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0] Volumetric cloud SH ambient strength; higher = brighter shadowed regions.
#define CIRRUS_MS_ISOTROPIC 1.0 // [0.0 0.25 0.5 0.75 1.0 1.5 2.0 3.0 4.0 6.0 8.0] Cirrus multiple-scattering source strength; higher = brighter, more filled cirrus bodies.

#define CLOUD_RECONSTRUCTION_MODE 1 // [0 1] 0 = continuous reconstruction, 1 = checkerboard reconstruction
#define CLOUD_TEMPORAL_UPSCALING 3   // [1 2 3 4] low-res render divisor (1 = full resolution)
// Continuous tracing uses the same scale as the relative cloud image allocation.
#if CLOUD_TEMPORAL_UPSCALING == 1
const vec2 CLOUD_CURRENT_SCALE = vec2(1.0);
#elif CLOUD_TEMPORAL_UPSCALING == 2
const vec2 CLOUD_CURRENT_SCALE = vec2(0.5);
#elif CLOUD_TEMPORAL_UPSCALING == 3
const vec2 CLOUD_CURRENT_SCALE = vec2(0.333333);
#else
const vec2 CLOUD_CURRENT_SCALE = vec2(0.25);
#endif // CLOUD_TEMPORAL_UPSCALING == 1
#define CLOUD_HISTORY_FRAMES 64 // [8 12 16 24 32 48 64 96] continuous history cap or checkerboard decay horizon

// 3. FOG - Air and boundary fog

const float eyeBrightnessHalflife = 3.0;

#define AIR_FOG
#define AIR_FOG_INTENSITY 1.0 // [0.0 0.25 0.5 0.75 1.0 1.5 2.0 3.0 5.0]
#define AIR_FOG_DENSITY_DAY 5.0 // [0.0 1.0 2.0 5.0 10.0 15.0 20.0 30.0 40.0 60.0]
#define AIR_FOG_DENSITY_DUSK 120.0 // [0.0 1.0 2.0 5.0 10.0 15.0 20.0 30.0 40.0 60.0 80.0 100.0 120.0 160.0 200.0 240.0 300.0]
#define AIR_FOG_DENSITY_NIGHT 80.0 // [0.0 1.0 2.0 5.0 10.0 15.0 20.0 30.0 40.0 60.0 80.0 100.0 120.0 160.0 200.0 240.0 300.0]
#define AIR_FOG_DENSITY_RAIN 80.0 // [0.0 5.0 10.0 20.0 30.0 40.0 60.0 80.0 100.0 120.0 160.0 200.0 256.0]
#define AIR_FOG_REFERENCE_HEIGHT_M 64.0 // [0.0 32.0 64.0 96.0 128.0]
#define AIR_FOG_SCALE_HEIGHT_M 8.0 // [4.0 8.0 12.0 32.0 48.0 64.0 96.0 128.0 192.0 256.0]
#define AIR_FOG_SKY_STRENGTH 1.0 // [0.0 0.25 0.5 0.75 1.0 1.5 2.0]
#define AIR_FOG_SHADOWS
#define EPIPOLAR_SLICES 512 // [256 512 1024 2048]
#define EPIPOLAR_SAMPLES 256 // [128 256 512 1024]
#define AIR_EPIPOLAR_SHADOW_STEPS 12 // [8 12 16 24 32 48 64]
#define EPIPOLAR_DEPTH_TOLERANCE 0.03 // [0.01 0.02 0.03 0.04 0.06 0.08]
#define EPIPOLAR_EDGE_EXTEND 16 // [0 4 8 16 32 64]

#define WATER_GODRAYS
#define WATER_GODRAYS_STRENGTH 3.0 // [0.5 1.0 1.5 2.0 3.0 4.0 6.0 8.0]
#define WATER_GODRAYS_STEPS 32 // [8 12 16 24 32 40 48]
#define WATER_GODRAYS_DISTANCE_M 16.0 // [2.0 4.0 6.0 8.0 12.0 16.0 24.0 32.0]

// All dimensions; independent of the analytic water fog.
#define BOUNDARY_FOG
#define BOUNDARY_FOG_START 0.7 // [0.25 0.4 0.5 0.6 0.7 0.8 0.9] render-distance fraction where the fade begins
#define BOUNDARY_FOG_STRENGTH 1.0 // [0.25 0.5 0.75 1.0 1.25 1.5 2.0]
#define BOUNDARY_FOG_HEIGHT_FADE 0.8 // [0.0 0.25 0.5 0.75 0.8 1.0] sky-facing dampening in the Overworld and End

// 4. SHADOWS - Shadows / PCSS / SSS

const int shadowMapResolution = 1536; // [1024 1536 2048 3072 4096 6144 8192]
const bool shadowHardwareFiltering = true;
const float sunPathRotation = -15.0; // [-60.0 -45.0 -30.0 -15.0 0.0 15.0 30.0 45.0 60.0]
const float shadowIntervalSize = 4.0;
const float shadowDistance = 128.0; // [64.0 96.0 128.0 192.0 256.0 384.0 512.0]
// Positive: cull shadow terrain at shadowDistance * mul; host default -1 leaves it unculled.
const float shadowDistanceRenderMul = 1.0;
// No-cull radius of reversed shadow culling; keep equal to shadowDistance.
const float voxelDistance = 128.0;

// Shadow depth remapped into [0.5-0.5*SCALE, 0.5+0.5*SCALE]; every producer/consumer
// of shadow depth must use the same map.
const float SHADOW_DEPTH_SCALE = 1.0 / 6.0;

// Non-plant receivers: Fernando 2005 blocker search + penumbra PCF; LOW falls back to one hardware-PCF lookup.
#define SHADOW_PCSS
#define SHADOW_BLOCKER_SAMPLES 4 // [2 3 4 5 6 8 10 12] Blocker taps; non-plant receivers.
#define SHADOW_BLOCKER_SEARCH_RADIUS 0.15 // [0.05 0.075 0.1 0.125 0.15 0.2 0.25 0.3] World-space search radius (m); non-plant receivers.
// Plant receivers only; the blocker gap is the tissue thickness estimate.
#define SHADOW_PLANT_BLOCKER_RADIUS_M 0.2 // [0.05 0.1 0.15 0.2 0.25 0.3 0.4 0.5] World-space SSS blocker search radius (m).
#define SHADOW_PLANT_BLOCKER_SAMPLES 4 // [2 3 4 5 6 8 10 12] Plant tissue thickness taps; independent of PCSS.
#define SHADOW_SUN_ANGULAR_RADIUS 0.02 // [0.01 0.02 0.03 0.04 0.05 0.06 0.08 0.10 0.12 0.15]
#define SHADOW_PCF_MIN_SAMPLES 2 // [1 2 3 4 5 6 8]
#define SHADOW_PCF_MAX_SAMPLES 8 // [6 8 10 12 16 20 24]
#define SHADOW_PCF_GAIN 1.0 // [0.25 0.5 0.75 1.0 1.25 1.5]
#define SHADOW_PENUMBRA_CAP_BOOST 1.0 // [0.0 0.5 1.0 1.5 2.0] Multiplier on the penumbra-radius cap; no sun-height dependence.
// Minimum PCSS filter radius in shadow-map texels: narrow penumbrae keep a
// non-degenerate disk instead of collapsing into the hardware bilinear footprint.
#define SHADOW_PENUMBRA_MIN_RADIUS_TEXELS 2.0
#define SHADOW_BLOCKER_DEPTH_TOLERANCE_M 0.0 // [0.0 0.05 0.1 0.15 0.2 0.3 0.5]

// SSS transmittance drives direct light; no AO/GI or external layer absorption.
// The amount comes from colortex1.a (LabPBR B, the built-in plant prior, the
// oldPBR fallback, or the unified particle prior). With SSS off, receivers shade
// as ordinary opaque surfaces; the thickness search runs with or without PCSS.
#define SHADOW_SSS
#define SHADOW_SSS_TRANSMISSION 1.0 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0] SSS transmission and sheen gain; the transmittance stays thickness-based.
#define SHADOW_SSS_SCREEN
#define SHADOW_SSS_SCREEN_DISTANCE 48.0 // [16.0 32.0 48.0 64.0 96.0] Meters; at most 12 depth-only reads.
#define SHADOW_SSS_FADE_START 0.75 // [0.5 0.6 0.65 0.7 0.75 0.8 0.85 0.9]

// Screen-projected ray toward the light; applied as a min() upper bound on the
// shadow-map result (Overworld and End).
#define CONTACT_SHADOW // Screen-space contact shadows alongside the shadow map.
#define CONTACT_SHADOW_STEPS 8 // [4 8 12 16 24] Depth samples per receiver in groups of four.
#define CONTACT_SHADOW_MAX_DISTANCE 24.0 // [4.0 6.0 8.0 10.0 12.0 16.0 24.0 32.0 48.0] world-space march reach cap (m); the reach scales with view distance.
#define CONTACT_SHADOW_THICKNESS 0.02 // [0.01 0.02 0.05 0.1 0.25 0.5 1.0] near-field occluder thickness slab (m); it also widens with view distance.
const float CONTACT_SHADOW_GAP_MIN_METERS = 0.005; // receiver self-occlusion guard (m)

// Zero sky light means no direct sunlight regardless of the shadow map.
#define UNDERGROUND_LEAK_FIX

// The End's fixed light axis can drop visible shadows under view-frustum
// shadow culling; reversed culling keeps a voxelDistance no-cull zone.
//#define END_SHADOW_CULLING_FIX

// 5. GLOBAL ILLUMINATION - Diffuse indirect (SSGI / RSM)

// Both SSGI and RSM supply SH for uncovered directions.
#define GI_MODE 0 // [0 1 2] 0=None 1=SSGI 2=ReflectiveShadowMap
// Trace implementation (GI_MODE 1): gi_history.fragment.
#define SSGI_STRENGTH 1.0 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0 3.0 4.0] Bounce gain after the bounce-only radiance limit; does not scale sky ambient. Ignored with SSGI_RECURSIVE_BOUNCE.
// Traces the previous frame's resolved scene color instead of current direct light; SSGI_STRENGTH is bypassed for energy conservation.
#define SSGI_RECURSIVE_BOUNCE
#define SSGI_STEPS 16 // [4 8 12 16 24 32 48 64] Total march steps per GI pixel, split evenly between two slices.
#define SSGI_MARCH_PIXELS 512.0 // [128.0 256.0 384.0 512.0 768.0 1024.0] March width cap in screen pixels; ignored by SSGI_SCREEN_EDGE_MARCH.
// Traces each bounce ray to its clipped screen exit instead of the SSGI_MARCH_PIXELS cap.
//#define SSGI_SCREEN_EDGE_MARCH
#define SSGI_THICKNESS 0.5 // [0.1 0.25 0.5 0.75 1.0 1.5 2.0] Sample geometry thickness in view-depth meters.
#define SSGI_RADIANCE_LIMIT 32.0 // [16.0 32.0 64.0 128.0 256.0 512.0] Bounds the unscaled SSGI bounce before strength and sky are added.
// GI history donors need 32 frames and the stored age occupies eight bits.
#define SSGI_HISTORY_FRAMES 64 // [32 48 64 80 96 112 128 160 192 224 255]
#define RSM_HISTORY_FRAMES 128 // [32 48 64 80 96 112 128 160 192 224 255]
#define RSM_SAMPLES 8 // [4 8 16 32 64]
#define RSM_RADIUS 8.0 // [2.0 4.0 8.0 12.0 16.0 24.0]
#define RSM_STRENGTH 1.5 // [0.0 0.25 0.5 0.75 1.0 1.5 2.0 2.5 3.0]
#define RSM_DIRECTIONAL_SKY // Directional sky visibility for RSM with GTAO; extra shading cost.
#define SSGI_DIRECTIONAL_SKY // Directional sky visibility for SSGI; extra GPU cost.

// 6. AO - Ambient occlusion

const float ambientOcclusionLevel = 1.0;

#define AO_MODE 0 // [0 1] 0=vanilla AO 1=GTAO
#define GTAO_SLICES 2 // [1 2 3 4 6 8 10 12] horizon slices per pixel
#define GTAO_RADIUS 1.5 // [0.5 1.0 1.5 2.0 3.0 4.0] view-space search radius (m)
#define GTAO_STRENGTH 1.0 // [0.25 0.5 0.75 1.0 1.25 1.5 2.0] AO contrast (exponent)
#define GTAO_HORIZON_STEPS 3 // [2 3 4 6 8] depth samples per horizon side
#define GTAO_FALLOFF_START 0.75 // [0.0 0.25 0.5 0.6 0.7 0.75 0.8 0.9 1.0] radius fraction where the falloff begins
#define GTAO_MULTIBOUNCE // albedo-dependent energy recovery (paper Eq. 12).
//#define VANILLA_AO_MULTIBOUNCE // albedo-dependent energy recovery for vanilla vertex AO.
// Temporal accumulation details: program/deferred/ao.fragment.
#define AO_TEMPORAL // temporal toggle: enables the history accumulation
#define AO_HISTORY_FRAMES 12 // [2 4 6 8 10 12 16 24 32 48] accumulated-average length cap (frames); fresh weight settles at 1/N
#define AO_HISTORY_DISTANCE_LIMIT 0.2 // [0.1 0.2 0.25 0.5 1.0 2.0] history rejection: max receiver-plane distance (m)
#define AO_HISTORY_NORMAL_DOT_FLOOR 0.866 // [0.5 0.71 0.82 0.866 0.91 0.94] history rejection: min normal dot (cos 30 deg)

// 7. LIGHTING - Lighting constants

// User-picked because MC_TEXTURE_FORMAT_LAB_PBR only exists when the resource
// pack declares format=lab-pbr; host mipmapping still follows the pack.
// 0 = LabPBR: specular G 0-229 F0, 230-237 predefined metals, 238-255 albedo-metal F0; B=aux (porosity/SSS), A=emission; normal XY plus reconstructed Z, B=AO.
// 1 = oldPBR: specular G=metalness, B=emission; RGB tangent normals. Deferred SSS
//     falls back to the built-in plant prior instead of B.
#define MATERIAL_FORMAT 0 // [0 1] 0=LabPBR 1=oldPBR
#define PBR_MODE 1 // [0 1 2] 0=PBR Resource Pack 1=Built-in PBR 2=No PBR
// First-person hand reads resource-pack normal and specular maps in PBR Resource Pack mode.
//#define HAND_PBR
// Metalness of the built-in PBR metal blocks; off renders them as dielectric surfaces.
//#define BUILTIN_PBR_METALS
// Material aux byte (colortex1.a): LabPBR resource-pack terrain, block and
// entity programs use _s.b when the atlas is bound (oldPBR falls back to the
// plant prior); Built-in PBR and No PBR use the plant prior for terrain and 0
// elsewhere; deferred particles write one unified SSS byte; hand, textured
// programs and the beacon beam write 0.
// Artistic glint strength on the chromatic mineral speckles of stone and
// deepslate ores (Built-in PBR terrain mode only).
#define ORE_SPECKLE_EMISSION 0.3 // [0.0 0.05 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.45 0.5 0.55 0.6 0.65 0.7 0.75 0.8 0.85 0.9 0.95]
// Tangent-space terrain normals from gamma-space Rec. 709 luminance, using
// one-atlas-texel central differences (Built-in PBR and No PBR; resource-pack
// normal maps are read only in PBR Resource Pack mode).
//#define BUILTIN_PBR_COLOR_NORMALS

// Vanilla block light radiance in scene-linear AP1: a 0..1 per-channel
// tint times the brightness, shared by deferred5 and the forward translucent passes.
#define VANILLA_LIGHT
#define VANILLA_LIGHT_BRIGHTNESS 3.0 // [0.25 0.5 0.75 1.0 1.25 1.5 1.75 2.0 2.25 2.5 2.75 3.0 3.25 3.5 3.75 4.0 4.25 4.5 4.75 5.0 5.25 5.5 5.75 6.0] vanilla block light brightness
#define VANILLA_LIGHT_COLOR_R 0.79 // [0.00 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.10 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.20 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.30 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.40 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.50 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.60 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.70 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.80 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.90 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.00] red channel
#define VANILLA_LIGHT_COLOR_G 0.53 // [0.00 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.10 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.20 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.30 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.40 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.50 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.60 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.70 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.80 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.90 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.00] green channel
#define VANILLA_LIGHT_COLOR_B 0.25 // [0.00 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.10 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.20 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.30 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.40 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.50 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.60 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.70 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.80 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.90 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.00] blue channel
#if defined(VANILLA_LIGHT)
const vec3 VANILLA_LIGHT_COLOR = vec3(VANILLA_LIGHT_COLOR_R, VANILLA_LIGHT_COLOR_G, VANILLA_LIGHT_COLOR_B) * VANILLA_LIGHT_BRIGHTNESS;
#else
const vec3 VANILLA_LIGHT_COLOR = vec3(0.0);
#endif // defined(VANILLA_LIGHT)

// Held glowing items add an eye-coincident colored point light on opaque and
// forward-lit surfaces; item.properties maps items to its color/level categories.
#define HELD_ITEM_LIGHT

// Scales the SH sky ambient; direct sun, AMBIENT_FLOOR and environment reflections are outside it.
#define SKY_AMBIENT_STRENGTH 1.0 // [0.0 0.05 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.45 0.5 0.55 0.6 0.65 0.7 0.75 0.8 0.85 0.9 0.95 1.0 1.05 1.1 1.15 1.2 1.25 1.3 1.35 1.4 1.45 1.5 1.55 1.6 1.65 1.7 1.75 1.8 1.85 1.9 1.95 2.0] sky SH ambient light intensity multiplier

// Ambient floor so caves never render fully black (lib/lighting/lights/ambient_light.glsl).
#define AMBIENT_FLOOR 0.005 // [0.0 0.005 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.10 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.20] minimum ambient light floor
#define NIGHT_VISION_BRIGHTNESS 1.0 // [0.0 0.25 0.5 0.75 1.0 1.5 2.0 3.0 4.0]

// Forward-lit opaque particles; some Iris builds ignore particles.ordering and keep the order.
//#define PARTICLE_FORWARD

// 8. WATER - Water surface

// Analytic water fog presets are direct linear AP1 coefficients (1/m),
// fitted to full-spectrum D65 renders: Ocean is a clear Great Barrier Reef
// reef/lagoon endmember; River is the clear-river baseline; Lake is clear
// oligotrophic Lake Taupo water. Custom uses the linear Rec.709-authored
// sliders below.
#define WATER_FOG_PRESET 3 // [0 1 2 3] 0=Ocean 1=River 2=Lake 3=Custom
#define WATER_FOG_SCATTERING_BRIGHTNESS 0.04 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.08 0.10 0.125 0.15 0.20 0.25 0.30 0.40] scattering coefficient scale (Custom preset)
#define WATER_FOG_SCATTERING_COLOR_R 0.30 // [0.00 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.10 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.20 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.30 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.40 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.50 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.60 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.70 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.80 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.90 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.00] red channel of the Custom scattering tint
#define WATER_FOG_SCATTERING_COLOR_G 0.40 // [0.00 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.10 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.20 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.30 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.40 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.50 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.60 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.70 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.80 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.90 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.00] green channel of the Custom scattering tint
#define WATER_FOG_SCATTERING_COLOR_B 0.40 // [0.00 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.10 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.20 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.30 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.40 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.50 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.60 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.70 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.80 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.90 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.00] blue channel of the Custom scattering tint
#define WATER_FOG_EXTINCTION_BRIGHTNESS 0.60 // [0.05 0.1 0.15 0.2 0.3 0.4 0.5 0.6 0.7 0.8 1.0 1.25 1.5 2.0 2.5 3.0 4.0] extinction coefficient scale (Custom preset)
#define WATER_FOG_EXTINCTION_COLOR_R 0.35 // [0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.10 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.20 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.30 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.40 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.50 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.60 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.70 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.80 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.90 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.00] red channel of the Custom extinction tint
#define WATER_FOG_EXTINCTION_COLOR_G 0.20 // [0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.10 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.20 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.30 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.40 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.50 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.60 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.70 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.80 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.90 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.00] green channel of the Custom extinction tint
#define WATER_FOG_EXTINCTION_COLOR_B 0.15 // [0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.10 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.20 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.30 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.40 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.50 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.60 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.70 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.80 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.90 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.00] blue channel of the Custom extinction tint

#define RAIN_WETNESS
#define RAIN_PUDDLES
#define RAIN_RIPPLES
#define RAIN_PUDDLE_COVERAGE 0.5 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8] puddle coverage threshold on water Worley fBm
#define RAIN_PUDDLE_SCALE_M 32 // [16 32 64 128 256] world-space wrap of the puddle pattern (m)
#define RAIN_RIPPLE_STRENGTH 4.0 // [0.25 0.5 0.75 1.0 1.25 1.5 2.0 2.5 3.0 3.5 4.0 5.0 6.0] slope strength on wet ground and water

#define OPAQUE_REFLECTION_MODE 0 // [0 1 2] 0=None 1=Sky environment only 2=Full SSR with sky fallback
#define OPAQUE_REFLECTION_ROUGHNESS_THRESHOLD 0.5 // [0.0 0.05 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.45 0.5 0.55 0.6 0.65 0.7 0.75 0.8 0.85 0.9 0.95 1.0] roughness at which the dielectric sheen fades out; metals keep their reflection response at every roughness. SSR fades out here in Full mode; surfaces above it keep the ambient term only, diffuse plus the analytic metal response
#define OPAQUE_REFLECTION_ROUGHNESS_TRANSITION 0.1 // [0.01 0.05 0.1 0.15 0.2 0.25 0.3 0.4 0.5] roughness span used to fade SSR out
// 0 = unfiltered, 1 = temporal denoising.
#define OPAQUE_SSR_FILTER 1 // [0 1]
#define OPAQUE_SSR_DEMODULATION

// History-color filtering: 0 = base, 2 = roughness/distance footprint; a
// biased filter on the VNDF sample, not a second GGX convolution.
#define OPAQUE_SSR_COLOR_MIPS 2 // [0 2]
#define OPAQUE_SSR_COLOR_MIP_SCALE 1.0 // [0.125 0.25 0.5 1.0 1.5 2.0]
#define OPAQUE_SSR_COLOR_MIP_MAX 5 // [2 3 4 5 6]
// Firefly clamp: the sun disk would otherwise flicker as bright sparkles through the filter.
#define OPAQUE_SSR_RADIANCE_LIMIT 12.0 // [2.0 4.0 8.0 12.0 16.0 24.0 32.0 64.0 128.0] cap on radiance sampled from the reflected scene

// Opaque SSR march budget (McGuire & Mara 2014); more steps extend reach, not hit accuracy.
#define OPAQUE_SSR_STEPS 12 // [8 12 16 20 24 32 40 48 64] opaque SSR march samples
#define OPAQUE_SSR_RECURSION_DECAY 1.0
#define OPAQUE_PBR_EMISSION_SCALE 3.0 // [0.0 0.25 0.5 0.75 1.0 1.5 2.0 2.5 3.0 4.0 5.0 6.0 8.0 10.0] PBR surface emission brightness multiplier.

#define WATER_SSR

#define SSR_QUARTER_DEPTH // trace both SSR paths with width/4, height/4 R16 depth

// Correct the hit once against the sampled surface depth inside its accepted bracket.
#define SSR_INTERPOLATION
// Bisection inside the accepted bracket for both SSR consumers, independent of SSR_INTERPOLATION.
#define SSR_BISECT
// Each iteration halves the march bracket; 4 keeps the hit within step/16 of the flip.
#define SSR_BISECT_STEPS 4 // [1 2 3 4 5 6] shared SSR bracket-bisection iterations

// Water SSR march budget (McGuire & Mara 2014).
#define WATER_SSR_STEPS 10 // [8 10 12 16 20 24 32] water SSR march samples

// LOW profile disables POM (normal evaluated at the plane position).
#define WATER_POM

// 0 = small waves, 1 = medium-large (more normal / POM layers).
#define WATER_SURFACE_QUALITY 0 // [0 1]

// 0 = 128 volume, one hardware sample; 1 = 128 volume, partial B-spline; 2 = 256 volume, partial B-spline.
#define CAUSTIC_SAMPLING 1 // [0 1 2]

// Small-wave height and slope gain.
#define WATER_RIVER_GAIN 1.0 // [0.0 0.5 1.0 1.5 2.0 2.5 3.0 3.69 5.0]

// Large-wave height and slope gain; 1.0 uses the baked amplitude.
#define WATER_LARGE_POM_HEIGHT 1.0 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0]

// LOW profile disables POM entirely, so these stay at defaults.
#define WATER_POM_COARSE_STEPS 4 // [2 3 4 5 6 8] coarse POM height-chase steps
#define WATER_POM_BISECT_STEPS 2 // [0 1 2 3 4] POM bisection refinement iterations

// Glass thin-layer optical depth at full texture alpha; 0 renders only the
// smooth dielectric surface. Scattering and absorption both scale with it.
#define GLASS_OPTICAL_DEPTH 1.0 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0 2.5 3.0 4.0] glass thin-layer optical depth

// 9. POST - Exposure, tonemapping, and screen effects

#define AE
#define AE_TARGET_LUMINANCE 0.18 // [0.08 0.10 0.12 0.14 0.16 0.18 0.20 0.22 0.24 0.26 0.28 0.30 0.32 0.34 0.36 0.38 0.40] Auto-exposure reference display key; 0.18 is middle gray
#define AE_ADAPTATION_STRENGTH 0.70 // [0.0 0.05 0.10 0.15 0.20 0.25 0.30 0.35 0.40 0.45 0.50 0.55 0.60 0.65 0.70 0.75 0.80 0.85 0.90 0.95 1.0] Scene-key EV compensation; 0=fixed exposure, 1=full compensation
#define AE_MAX_EXPOSURE 12.0 // [2.0 4.0 6.0 8.0 10.0 12.0 14.0 16.0 20.0 24.0 32.0] Auto-exposure gain ceiling; caps brightening of dark scenes

#define TONEMAP_MODE 5 // [3 4 5 6 7 8 10 13 14 15 16 17] 3=OpenDRT (Presets) 4=AMD LPM 5=GT7 6=ACES Hill Fit 7=Hable Filmic 8=ACES Narkowicz Fit 10=Hejl 2015 13=Stylized AgX Fit 14=ACES 2 Fit 15=OpenDRT Standard Fit 16=AgX Base Fit 17=Uchimura
#define TONEMAP_EXPOSURE 0.0 // [-2.0 -1.9 -1.8 -1.7 -1.6 -1.5 -1.4 -1.3 -1.2 -1.1 -1.0 -0.9 -0.8 -0.7 -0.6 -0.5 -0.4 -0.3 -0.2 -0.1 0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8 1.9 2.0] Manual exposure (EV), applied before auto-exposure

// OpenDRT official presets; every raw DRT parameter is fixed in
// lib/color/tonemap/tonemap_opendrt_presets.glsl.
#define TONEMAP_ODT_LOOK 0 // [0 1 2 3 4 5 6] OpenDRT v1.1.0 look preset
#define TONEMAP_ODT_TONESCALE 0 // [0 1 2 3 4 5 6 7 8 9 10 11 12 13] OpenDRT tonescale preset; 0 uses the selected look

// Both AgX fits apply the shared grading controls to encoded curve values.
#define AGX_LOOK
#define AGX_LOOK_PRESET 3 // [0 1 2 3] 0=None 1=Golden 2=Punchy 3=Custom
#define AGX_LOOK_OFFSET_R 0.0 // [-0.10 -0.09 -0.08 -0.07 -0.06 -0.05 -0.04 -0.03 -0.02 -0.01 0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.10] red lift
#define AGX_LOOK_OFFSET_G 0.0 // [-0.10 -0.09 -0.08 -0.07 -0.06 -0.05 -0.04 -0.03 -0.02 -0.01 0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.10] green lift
#define AGX_LOOK_OFFSET_B 0.0 // [-0.10 -0.09 -0.08 -0.07 -0.06 -0.05 -0.04 -0.03 -0.02 -0.01 0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.10] blue lift
#define AGX_LOOK_SLOPE_R 1.0 // [0.5 0.55 0.6 0.65 0.7 0.75 0.8 0.85 0.9 0.95 1.0 1.05 1.1 1.15 1.2 1.25 1.3 1.35 1.4 1.45 1.5] red gain
#define AGX_LOOK_SLOPE_G 1.0 // [0.5 0.55 0.6 0.65 0.7 0.75 0.8 0.85 0.9 0.95 1.0 1.05 1.1 1.15 1.2 1.25 1.3 1.35 1.4 1.45 1.5] green gain
#define AGX_LOOK_SLOPE_B 1.0 // [0.5 0.55 0.6 0.65 0.7 0.75 0.8 0.85 0.9 0.95 1.0 1.05 1.1 1.15 1.2 1.25 1.3 1.35 1.4 1.45 1.5] blue gain
#define AGX_LOOK_CONTRAST 1.1 // [0.6 0.65 0.7 0.75 0.8 0.85 0.9 0.95 1.0 1.05 1.1 1.15 1.2 1.25 1.3 1.35 1.4 1.45 1.5 1.55 1.6] contrast exponent applied to all channels
#define AGX_LOOK_SATURATION 1.1 // [0.0 0.5 0.55 0.6 0.65 0.7 0.75 0.8 0.85 0.9 0.95 1.0 1.05 1.1 1.15 1.2 1.25 1.3 1.35 1.4 1.45 1.5] look saturation

// #define PURKINJE_EFFECT // Requires AE: rod-vision night grading driven by the exposure state.
#define PURKINJE_STRENGTH 0.8 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0] Night vision strength
// Exposure-derived keys: the 16x full-adaptation threshold exceeds the default AE_MAX_EXPOSURE ceiling.
const float PURKINJE_SCOTOPIC_KEY = AE_TARGET_LUMINANCE / 16.0;
const float PURKINJE_PHOTOPIC_KEY = AE_TARGET_LUMINANCE / 2.0;
const float PURKINJE_CONE_LUMINANCE = 0.35;
// Scene-linear AP1 tint.
const vec3 PURKINJE_TINT = vec3(0.5439633275, 0.6406695950, 0.9503120034);

#define BLOOM
#define BLOOM_STRENGTH 0.1 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8 1.9 2.0]
// Blends fogged or underwater scene color toward the normalized bloom atlas; requires BLOOM.
#define BLOOMY_FOG
#define BLOOMY_FOG_STRENGTH 1.0 // [0.25 0.5 0.75 1.0]
// IGN grain hides R11G11B10F/8-bit banding; screen-fixed, so a still camera accumulates it.
#define COLOR_DITHER
#define COLOR_DITHER_STRENGTH 1.0 // [0.25 0.5 0.75 1.0 1.25 1.5 2.0] Color dither strength: 0.5=conservative, 1.0=default, 2.0=aggressive

#define CAS
#define CAS_SHARPNESS 0.75 // [0.05 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.45 0.5 0.55 0.6 0.65 0.7 0.75 0.8 0.85 0.9 0.95 1.0]

//#define DOF
#define DOF_STRENGTH 1.0 // [0.5 1.0 1.5 2.0 3.0 4.0] Lens scale; radius capped at 8 pixels at 1080p
#define DOF_QUALITY 1 // [0 1 2] Support/color taps: 6/8, 10/12, 12/24
//#define MOTION_BLUR
#define MB_STRENGTH 1.0 // [0.0 0.05 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.45 0.5 0.55 0.6 0.65 0.7 0.75 0.8 0.85 0.9 0.95 1.0]

#define TAA_RECONSTRUCTION 0 // [0 1] 0=Bilinear 1=Cubic
#define TAA_JITTER 0 // [0 1] 0=Halton8 1=R2
#define TAA_HISTORY_WEIGHT 0.90 // [0.70 0.75 0.80 0.85 0.90 0.95 0.97]
#define TAA_MOTION_REJECTION 0.50 // [0.00 0.25 0.50 0.75 1.00]
#define TAA_REACTIVE_STRENGTH 0.50 // [0.00 0.25 0.50 0.75 1.00]

//#define INFO_EASTER_EGG

// 10. UI-ONLY - display-only pseudo options, never read by shader code

// Inert settings buttons; text comes from the lang files. Keep every name in
// the shaders.properties screen lists and both lang files.
#define ABOUT 0 //[0]
#define INFO_LICENSE 0 //[0]
#define INFO_PROFILE 0 //[0]
#define INFO_TOOLTIPS 0 //[0]

// Plant wind - precomputed turbulent drag and damped elastic response.
#define PLANT_WIND
#define PLANT_WIND_STRENGTH 1.0 // [0.25 0.5 0.75 1.0 1.25 1.5 2.0] Wind load multiplier.
#define PLANT_WIND_GRASS 1.0 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0] Rooted-plant compliance.
#define PLANT_WIND_LEAVES 1.0 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0] Canopy compliance.

// Rebuild opaque terrain and translucent water/glass shading bases from derivatives; off keeps their vertex attributes.
#define DERIVATIVE_TBN
// Rebuild opaque entity shading bases from derivatives; off keeps their vertex attributes.
#define ENTITY_DERIVATIVE_TBN
#define TERRAIN_PARALLAX_MODE 0 // [0 1 2 3] Off, Smooth Parallax, Voxel Stepping or Analytic Smooth Parallax.
#define TERRAIN_PARALLAX_SMOOTH_DEPTH 1.0 // [0.05 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.2 1.4 1.6 1.8 2.0 2.25 2.5 2.75 3.0 3.5 4.0 4.5 5.0 6.0 7.0 8.0 9.0 10.0] Smooth Parallax depth scale.
#define TERRAIN_PARALLAX_VOXEL_DEPTH 1.0 // [0.05 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.2 1.4 1.6 1.8 2.0 2.25 2.5 2.75 3.0 3.5 4.0 4.5 5.0 6.0 7.0 8.0 9.0 10.0] Voxel Stepping depth scale.
#define TERRAIN_PARALLAX_ANALYTIC_DEPTH 1.0 // [0.05 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.2 1.4 1.6 1.8 2.0 2.25 2.5 2.75 3.0 3.5 4.0 4.5 5.0 6.0 7.0 8.0 9.0 10.0] Analytic Smooth Parallax depth scale.
#define TERRAIN_PARALLAX_STEPS 12 // [8 12 16 24 32 40 48 56 64 72 80 88 96 104 112 120 128] Coarse height-map march steps in Smooth Parallax.
#define TERRAIN_PARALLAX_VOXEL_STEPS 32 // [16 24 32 48 64 80 96 128] Maximum texel boundary iterations in Voxel Stepping.
#define TERRAIN_PARALLAX_ANALYTIC_STEPS 32 // [16 24 32 48 64 80 96 128] Maximum bilinear cells per analytic trace.
#define TERRAIN_PARALLAX_BISECT_STEPS 3 // [2 3 4 5 6 7 8 9 10 11 12 13 14 15 16] Bisection iterations for the hit bracket.
#define TERRAIN_PARALLAX_SMOOTH_NORMALS 1 // [0 1] Smooth Parallax normal source: 0 = resource pack map, 1 = height gradient.
#define TERRAIN_PARALLAX_VOXEL_NORMALS 1 // [0 1 2] Voxel Stepping normal source: 0 = resource pack map, 1 = top map with stepped sides, 2 = face normals.
#define TERRAIN_PARALLAX_ANALYTIC_NORMALS 1 // [0 1] Analytic normal source, 0 for the resource pack map and 1 for the height gradient.
#define TERRAIN_PARALLAX_INTERPOLATION
#define TERRAIN_PARALLAX_BISECT

// Nether environment: irradiance, fog radiance, and ten-percent visibility distance.
#define NETHER_AMBIENT_STRENGTH 0.4 // [0.1 0.2 0.3 0.4 0.6 0.8 1.0]
#define NETHER_FOG_STRENGTH 0.12 // [0.03 0.06 0.09 0.12 0.18 0.24 0.36]
#define NETHER_FOG_DISTANCE_M 300.0 // [64.0 96.0 128.0 160.0 192.0 256.0 300.0 384.0]
#define NETHER_BIOME_SATURATION 0.55 // [0.0 0.25 0.55 0.75 1.0]

// Lower-hemisphere environment radiance from a virtual lava sea, folded into
// the Nether sky SH; ambient AO and SSGI directional visibility control its
// contribution.
#define NETHER_VIRTUAL_LAVA_DIFFUSE
#define NETHER_VIRTUAL_LAVA_STRENGTH 1.0 // [0.5 1.0 1.5 2.0 3.0 4.0]

// 11. DERIVED STATE - internal pass toggles computed from the options above

#if defined(VOXY) && VOXY == 2 && !defined(DISTANT_HORIZONS)
#define VOXY_ACTIVE
#endif // defined(VOXY) && VOXY == 2 && !defined(DISTANT_HORIZONS)
#if defined(DISTANT_HORIZONS) || defined(VOXY_ACTIVE)
#define DISTANT_SCENE_ACTIVE
#endif // defined(DISTANT_HORIZONS) || defined(VOXY_ACTIVE)
#if defined(PROGRAM_DH_WATER) || defined(PROGRAM_VOXY_TRANSLUCENT_RESOLVE)
#define DISTANT_SURFACE_ACTIVE
#endif // defined(PROGRAM_DH_WATER) || defined(PROGRAM_VOXY_TRANSLUCENT_RESOLVE)

// Canonical dimension sets; content guards use these instead of raw set tests.
#if defined(WORLD_OVERWORLD) || defined(WORLD_END)
#define DIM_OVERWORLD_OR_END
#endif // defined(WORLD_OVERWORLD) || defined(WORLD_END)
#if defined(WORLD_NETHER) || defined(WORLD_END)
#define DIM_NETHER_OR_END
#endif // defined(WORLD_NETHER) || defined(WORLD_END)

#if defined(DIM_NETHER_OR_END)
#undef VOLUMETRIC_CLOUDS
#undef CIRRUS
#undef CLOUD_SHADOWS
#undef CLOUD_LIGHT_FINE_EROSION
#endif // defined(DIM_NETHER_OR_END)

#if defined(WORLD_NETHER) && GI_MODE == 2
#define ACTIVE_GI_MODE 0
#else
#define ACTIVE_GI_MODE GI_MODE
#endif // defined(WORLD_NETHER) && GI_MODE == 2

// PBR_TEXTURES_ACTIVE is the only gate for the resource-pack normals and specular samples.
#if PBR_MODE == 0
#define PBR_TEXTURES_ACTIVE
#endif // PBR_MODE == 0
#if defined(HAND_PBR) && defined(PBR_TEXTURES_ACTIVE)
#define HAND_PBR_ACTIVE
#endif // defined(HAND_PBR) && defined(PBR_TEXTURES_ACTIVE)
#if PBR_MODE == 1
#define BUILTIN_PBR_ACTIVE
#endif // PBR_MODE == 1

// Internal toggles; a plain `#ifdef NAME` outside the registration block below
// would register one as a hidden user option (default on).

// Shadow programs that draw terrain: the base fallback plus the solid and cutout layers.
#if defined(PROGRAM_SHADOW) || defined(PROGRAM_SHADOW_SOLID) || defined(PROGRAM_SHADOW_CUTOUT)
#define SHADOW_TERRAIN_ACTIVE
#endif // defined(PROGRAM_SHADOW) || defined(PROGRAM_SHADOW_SOLID) || defined(PROGRAM_SHADOW_CUTOUT)

#if defined(PLANT_WIND) && defined(WORLD_OVERWORLD) && (defined(PROGRAM_GBUFFERS_TERRAIN) || defined(PROGRAM_GBUFFERS_TERRAIN_SOLID) || defined(PROGRAM_GBUFFERS_TERRAIN_CUTOUT))
#define PLANT_WIND_TERRAIN_ACTIVE
#endif // defined(PLANT_WIND) && defined(WORLD_OVERWORLD) && (defined(PROGRAM_GBUFFERS_TERRAIN) || defined(PROGRAM_GBUFFERS_TERRAIN_SOLID) || defined(PROGRAM_GBUFFERS_TERRAIN_CUTOUT))
#if defined(PLANT_WIND) && defined(WORLD_OVERWORLD) && defined(SHADOW_TERRAIN_ACTIVE)
#define PLANT_WIND_SHADOW_ACTIVE
#endif // defined(PLANT_WIND) && defined(WORLD_OVERWORLD) && defined(SHADOW_TERRAIN_ACTIVE)

// Opaque programs whose vertex stage carries a real per-primitive material class.
#if defined(PROGRAM_GBUFFERS_TERRAIN) || defined(PROGRAM_GBUFFERS_TERRAIN_SOLID) || defined(PROGRAM_GBUFFERS_TERRAIN_CUTOUT)
#define GBUFFER_TERRAIN_ACTIVE
#endif // defined(PROGRAM_GBUFFERS_TERRAIN) || defined(PROGRAM_GBUFFERS_TERRAIN_SOLID) || defined(PROGRAM_GBUFFERS_TERRAIN_CUTOUT)

#if TERRAIN_PARALLAX_MODE > 0 && defined(PBR_TEXTURES_ACTIVE) && defined(GBUFFER_TERRAIN_ACTIVE) && MATERIAL_FORMAT == 0
#define TERRAIN_PARALLAX_ACTIVE
#if TERRAIN_PARALLAX_MODE == 2
#define TERRAIN_PARALLAX_VOXEL_ACTIVE
#endif // TERRAIN_PARALLAX_MODE == 2
#endif // TERRAIN_PARALLAX_MODE > 0 && defined(PBR_TEXTURES_ACTIVE) && defined(GBUFFER_TERRAIN_ACTIVE) && MATERIAL_FORMAT == 0

#if defined(TERRAIN_PARALLAX_ACTIVE) && TERRAIN_PARALLAX_MODE == 1 && TERRAIN_PARALLAX_SMOOTH_NORMALS == 1
#define TERRAIN_PARALLAX_SMOOTH_HEIGHT_NORMALS_ACTIVE
#endif // defined(TERRAIN_PARALLAX_ACTIVE) && TERRAIN_PARALLAX_MODE == 1 && TERRAIN_PARALLAX_SMOOTH_NORMALS == 1

#if defined(TERRAIN_PARALLAX_ACTIVE) && TERRAIN_PARALLAX_MODE == 2 && TERRAIN_PARALLAX_VOXEL_NORMALS > 0
#define TERRAIN_PARALLAX_VOXEL_FACE_NORMALS_ACTIVE
#endif // defined(TERRAIN_PARALLAX_ACTIVE) && TERRAIN_PARALLAX_MODE == 2 && TERRAIN_PARALLAX_VOXEL_NORMALS > 0

#if defined(TERRAIN_PARALLAX_VOXEL_FACE_NORMALS_ACTIVE) && TERRAIN_PARALLAX_VOXEL_NORMALS == 2
#define TERRAIN_PARALLAX_VOXEL_TOP_FACE_NORMALS_ACTIVE
#endif // defined(TERRAIN_PARALLAX_VOXEL_FACE_NORMALS_ACTIVE) && TERRAIN_PARALLAX_VOXEL_NORMALS == 2

#if defined(TERRAIN_PARALLAX_SMOOTH_HEIGHT_NORMALS_ACTIVE) || defined(TERRAIN_PARALLAX_VOXEL_FACE_NORMALS_ACTIVE)
#define TERRAIN_PARALLAX_GENERATED_NORMALS_ACTIVE
#elif defined(TERRAIN_PARALLAX_ACTIVE) && TERRAIN_PARALLAX_MODE == 3 && TERRAIN_PARALLAX_ANALYTIC_NORMALS == 1
#define TERRAIN_PARALLAX_GENERATED_NORMALS_ACTIVE
#endif // defined(TERRAIN_PARALLAX_SMOOTH_HEIGHT_NORMALS_ACTIVE) || defined(TERRAIN_PARALLAX_VOXEL_FACE_NORMALS_ACTIVE)

#if defined(DERIVATIVE_TBN) && (defined(GBUFFER_TERRAIN_ACTIVE) || defined(PROGRAM_GBUFFERS_WATER))
#define DERIVATIVE_TBN_ACTIVE
#endif // defined(DERIVATIVE_TBN) && (defined(GBUFFER_TERRAIN_ACTIVE) || defined(PROGRAM_GBUFFERS_WATER))
#if defined(ENTITY_DERIVATIVE_TBN) && defined(PROGRAM_GBUFFERS_ENTITIES)
#define ENTITY_DERIVATIVE_TBN_ACTIVE
#endif // defined(ENTITY_DERIVATIVE_TBN) && defined(PROGRAM_GBUFFERS_ENTITIES)

// Internal gate, not a user option; 0 isolates the gated consumers.
#define WATER_NORMAL_ENABLED 1
#if defined(PROGRAM_GBUFFERS_WATER) && WATER_NORMAL_ENABLED != 0
#define WATER_SURFACE_POSITION_ACTIVE
#endif // defined(PROGRAM_GBUFFERS_WATER) && WATER_NORMAL_ENABLED != 0
#if defined(WATER_SURFACE_POSITION_ACTIVE) && defined(HAS_AT_TANGENT) && !defined(DERIVATIVE_TBN_ACTIVE)
#define WATER_SURFACE_TANGENT_ACTIVE
#endif // defined(WATER_SURFACE_POSITION_ACTIVE) && defined(HAS_AT_TANGENT) && !defined(DERIVATIVE_TBN_ACTIVE)

// RSM reads reflectance + shadow-view normals from every non-water caster;
// without RSM only the cutout alpha test needs the atlas.
#if ACTIVE_GI_MODE == 2 && (defined(SHADOW_TERRAIN_ACTIVE) || defined(PROGRAM_SHADOW_ENTITIES) || defined(PROGRAM_SHADOW_BLOCK))
#define SHADOW_RSM_PAYLOAD_ACTIVE
#endif // ACTIVE_GI_MODE == 2 && (defined(SHADOW_TERRAIN_ACTIVE) || defined(PROGRAM_SHADOW_ENTITIES) || defined(PROGRAM_SHADOW_BLOCK))
#if defined(SHADOW_RSM_PAYLOAD_ACTIVE) || defined(USE_DISCARD)
#define SHADOW_TEXCOORD_ACTIVE
#endif // defined(SHADOW_RSM_PAYLOAD_ACTIVE) || defined(USE_DISCARD)

#if defined(TAAU) && defined(TAA)
#define TAAU_ACTIVE
#endif // defined(TAAU) && defined(TAA)

#if defined(BLOOM) && defined(BLOOMY_FOG)
#define BLOOMY_FOG_ACTIVE
#endif // defined(BLOOM) && defined(BLOOMY_FOG)

// The Default look preset is identity; compile it out with the disabled toggle.
#if defined(AGX_LOOK) && AGX_LOOK_PRESET != 0
#define AGX_LOOK_ACTIVE
#endif // defined(AGX_LOOK) && AGX_LOOK_PRESET != 0

#if defined(RAIN_WETNESS) && defined(WORLD_OVERWORLD) && (defined(PROGRAM_GBUFFERS_TERRAIN) || defined(PROGRAM_GBUFFERS_TERRAIN_SOLID) || defined(PROGRAM_GBUFFERS_TERRAIN_CUTOUT))
#define RAIN_WETNESS_ACTIVE
#endif // defined(RAIN_WETNESS) && defined(WORLD_OVERWORLD) && (defined(PROGRAM_GBUFFERS_TERRAIN) || defined(PROGRAM_GBUFFERS_TERRAIN_SOLID) || defined(PROGRAM_GBUFFERS_TERRAIN_CUTOUT))

#if defined(RAIN_WETNESS_ACTIVE) && (defined(RAIN_PUDDLES) || defined(RAIN_RIPPLES))
#define RAIN_WETNESS_POSITION_ACTIVE
#endif // defined(RAIN_WETNESS_ACTIVE) && (defined(RAIN_PUDDLES) || defined(RAIN_RIPPLES))

#if OPAQUE_REFLECTION_MODE == 2
#define OPAQUE_SSR
#endif // OPAQUE_REFLECTION_MODE == 2

#if OPAQUE_REFLECTION_MODE == 1 || OPAQUE_REFLECTION_MODE == 2
#define MATERIAL_REFLECTION_ACTIVE
#endif // OPAQUE_REFLECTION_MODE == 1 || OPAQUE_REFLECTION_MODE == 2

#if defined(WATER_SSR) || defined(OPAQUE_SSR)
#define SSR_DEPTH_ACTIVE
#endif // defined(WATER_SSR) || defined(OPAQUE_SSR)

#if defined(SSR_DEPTH_ACTIVE) && defined(SSR_QUARTER_DEPTH)
#define SSR_QUARTER_DEPTH_ACTIVE
#endif // defined(SSR_DEPTH_ACTIVE) && defined(SSR_QUARTER_DEPTH)

#if defined(WORLD_OVERWORLD) && defined(AIR_FOG) && defined(AIR_FOG_SHADOWS)
#define AIR_EPIPOLAR_ACTIVE
#endif // defined(WORLD_OVERWORLD) && defined(AIR_FOG) && defined(AIR_FOG_SHADOWS)

#if defined(WORLD_OVERWORLD) && defined(WATER_GODRAYS)
#define WATER_EPIPOLAR_ACTIVE
#endif // defined(WORLD_OVERWORLD) && defined(WATER_GODRAYS)
#if defined(AIR_EPIPOLAR_ACTIVE) || defined(WATER_EPIPOLAR_ACTIVE)
#define EPIPOLAR_ACTIVE
#endif // defined(AIR_EPIPOLAR_ACTIVE) || defined(WATER_EPIPOLAR_ACTIVE)

// Direct-light cloud shadows exist only with a compiled volumetric layer.
#if defined(WORLD_OVERWORLD) && defined(VOLUMETRIC_CLOUDS) && defined(CLOUD_SHADOWS)
#define CLOUD_SHADOW_ACTIVE
#endif // defined(WORLD_OVERWORLD) && defined(VOLUMETRIC_CLOUDS) && defined(CLOUD_SHADOWS)

// Any compiled cloud layer; the screen cloud compositor and its consumers gate on it.
#if defined(VOLUMETRIC_CLOUDS) || defined(CIRRUS)
#define CLOUD_LAYERS_ACTIVE
#endif // defined(VOLUMETRIC_CLOUDS) || defined(CIRRUS)

// Standalone AO exists only without GI; guards stay numeric because
// AO_MODE/GI_MODE are enum options.
#if AO_MODE == 1 && ACTIVE_GI_MODE == 0
#define GTAO
#endif // AO_MODE == 1 && ACTIVE_GI_MODE == 0

// RSM + GTAO only; occluders tint the sky light by direction.
#if defined(RSM_DIRECTIONAL_SKY) && ACTIVE_GI_MODE == 2 && AO_MODE == 1
#define RSM_DIRECTIONAL_SKY_ACTIVE
#endif // defined(RSM_DIRECTIONAL_SKY) && ACTIVE_GI_MODE == 2 && AO_MODE == 1

// Weights the sky environment by the directions that stay open.
#if defined(SSGI_DIRECTIONAL_SKY) && ACTIVE_GI_MODE == 1
#define SSGI_DIRECTIONAL_SKY_ACTIVE
#endif // defined(SSGI_DIRECTIONAL_SKY) && ACTIVE_GI_MODE == 1

#if defined(AO_TEMPORAL)
#define AO_TEMPORAL_ENABLED
#endif // defined(AO_TEMPORAL)

// 12. IRIS OPTION REGISTRATION - canonical recognition references

// A bare define becomes a user option only via a plain, comment-free
// `#ifdef NAME` / `#ifndef NAME` line in the include component; `#if
// defined(NAME)` does not count and an unregistered candidate silently drops
// from the settings screen. shaders.properties uses the numeric AO_MODE/GI_MODE gates.

// Post
#ifdef TAA
#endif // TAA
#ifdef TAAU
#endif // TAAU
#ifdef DOF
#endif // DOF
#ifdef MOTION_BLUR
#endif // MOTION_BLUR
#ifdef BLOOM
#endif // BLOOM
#ifdef BLOOMY_FOG
#endif // BLOOMY_FOG
#ifdef COLOR_DITHER
#endif // COLOR_DITHER
#ifdef AE
#endif // AE
#ifdef AGX_LOOK
#endif // AGX_LOOK
#ifdef CAS
#endif // CAS
#ifdef PURKINJE_EFFECT
#endif // PURKINJE_EFFECT
#ifdef INFO_EASTER_EGG
#endif // INFO_EASTER_EGG
// Sky
#ifdef STAR_MAP_BICUBIC
#endif // STAR_MAP_BICUBIC
#ifdef PLANT_WIND
#endif // PLANT_WIND
#ifdef DERIVATIVE_TBN
#endif // DERIVATIVE_TBN
#ifdef ENTITY_DERIVATIVE_TBN
#endif // ENTITY_DERIVATIVE_TBN
// Terrain
#ifdef TERRAIN_PARALLAX_INTERPOLATION
#endif // TERRAIN_PARALLAX_INTERPOLATION
#ifdef TERRAIN_PARALLAX_BISECT
#endif // TERRAIN_PARALLAX_BISECT
// Clouds
#ifdef VOLUMETRIC_CLOUDS
#endif // VOLUMETRIC_CLOUDS
#ifdef CLOUD_SHADOWS
#endif // CLOUD_SHADOWS
#ifdef CLOUD_LIGHT_FINE_EROSION
#endif // CLOUD_LIGHT_FINE_EROSION
#ifdef CIRRUS
#endif // CIRRUS
// Fog
#ifdef AIR_FOG
#endif // AIR_FOG
#ifdef WATER_GODRAYS
#endif // WATER_GODRAYS
#ifdef AIR_FOG_SHADOWS
#endif // AIR_FOG_SHADOWS
#ifdef BOUNDARY_FOG
#endif // BOUNDARY_FOG
// Shadows
#ifdef SHADOW_PCSS
#endif // SHADOW_PCSS
#ifdef SHADOW_SSS
#endif // SHADOW_SSS
#ifdef SHADOW_SSS_SCREEN
#endif // SHADOW_SSS_SCREEN
#ifdef CONTACT_SHADOW
#endif // CONTACT_SHADOW
#ifdef UNDERGROUND_LEAK_FIX
#endif // UNDERGROUND_LEAK_FIX
#ifdef END_SHADOW_CULLING_FIX
#endif // END_SHADOW_CULLING_FIX
// Ambient occlusion
#ifdef AO_TEMPORAL
#endif // AO_TEMPORAL
#ifdef GTAO_MULTIBOUNCE
#endif // GTAO_MULTIBOUNCE
#ifdef VANILLA_AO_MULTIBOUNCE
#endif // VANILLA_AO_MULTIBOUNCE
// GI
#ifdef SSGI_RECURSIVE_BOUNCE
#endif // SSGI_RECURSIVE_BOUNCE
#ifdef SSGI_SCREEN_EDGE_MARCH
#endif // SSGI_SCREEN_EDGE_MARCH
#ifdef RSM_DIRECTIONAL_SKY
#endif // RSM_DIRECTIONAL_SKY
#ifdef SSGI_DIRECTIONAL_SKY
#endif // SSGI_DIRECTIONAL_SKY
// Water
#ifdef OPAQUE_SSR_DEMODULATION
#endif // OPAQUE_SSR_DEMODULATION
#ifdef WATER_SSR
#endif // WATER_SSR
#ifdef SSR_BISECT
#endif // SSR_BISECT
#ifdef SSR_QUARTER_DEPTH
#endif // SSR_QUARTER_DEPTH
#ifdef SSR_INTERPOLATION
#endif // SSR_INTERPOLATION
#ifdef WATER_POM
#endif // WATER_POM
#ifdef RAIN_WETNESS
#endif // RAIN_WETNESS
#ifdef RAIN_PUDDLES
#endif // RAIN_PUDDLES
#ifdef RAIN_RIPPLES
#endif // RAIN_RIPPLES
// Particles
#ifdef PARTICLE_FORWARD
#endif // PARTICLE_FORWARD
// Nether
#ifdef NETHER_VIRTUAL_LAVA_DIFFUSE
#endif // NETHER_VIRTUAL_LAVA_DIFFUSE
// Ambient light
#ifdef VANILLA_LIGHT
#endif // VANILLA_LIGHT
#ifdef HELD_ITEM_LIGHT
#endif // HELD_ITEM_LIGHT
// Material
#ifdef HAND_PBR
#endif // HAND_PBR
#ifdef BUILTIN_PBR_COLOR_NORMALS
#endif // BUILTIN_PBR_COLOR_NORMALS
#ifdef BUILTIN_PBR_METALS
#endif // BUILTIN_PBR_METALS

#endif // !defined(VOXY_CONFIG_ONLY)

#endif // LIB_CONTRACT_SETTINGS_GLSL
