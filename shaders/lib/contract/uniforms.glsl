#ifndef LIB_CONTRACT_UNIFORMS_GLSL
#define LIB_CONTRACT_UNIFORMS_GLSL

#include "/lib/contract/settings.glsl"

// Consolidated uniform contract: every uniform shared libraries use is declared
// here exactly once, grouped by owner. Iris built-ins are injected by the host;
// custom uniforms, textures, and images are declared in shaders.properties.
// Compute-entry image uniforms (uimg_*) stay in their own files because each
// pass's format layout qualifier differs.

// ==========================================================================
// Iris built-in uniforms (injected by Iris; no properties line)
// ==========================================================================

// -- Matrices --
uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferProjection;
uniform mat4 gbufferProjectionInverse;
#if defined(DISTANT_HORIZONS)
uniform mat4 dhProjection;
uniform mat4 dhProjectionInverse;
uniform mat4 dhPreviousProjection;
uniform int dhRenderDistance;
uniform sampler2D dhDepthTex0;
uniform sampler2D dhDepthTex1;
#elif defined(VOXY_ACTIVE)
uniform sampler2D vxDepthTexOpaque;
uniform sampler2D vxDepthTexTrans;
uniform int vxRenderDistance;
uniform mat4 vxProj;
uniform mat4 vxProjInv;
uniform mat4 vxProjPrev;
#endif // defined(DISTANT_HORIZONS)

// -- Alpha test (effective reference of the current draw) --
uniform float alphaTestRef;

// -- Camera / view --
uniform vec3 cameraPosition;
uniform ivec3 cameraPositionInt; // absolute integer camera position (rain texture anchoring)
uniform vec3 cameraPositionFract; // absolute fractional camera position
uniform float near;
uniform float far;
uniform float viewWidth;
uniform float viewHeight;
uniform ivec2 eyeBrightnessSmooth; // water sky access (block/sky brightness, /240)

// -- Time (Iris system built-ins) --
uniform float frameTimeCounter;
uniform float frameTime;
uniform int frameCounter;

// -- Previous-frame transforms (world space; supplied by Iris every frame,
//    shared by TAA, cloud temporal, GTAO) --
uniform vec3 previousCameraPosition;
uniform mat4 gbufferPreviousModelView;
uniform mat4 gbufferPreviousProjection;

// -- World / weather --
uniform float wetness;

// -- Status (Iris built-in) --
uniform int isEyeInWater;
uniform float nightVision;

// -- Per-entity (Iris built-ins) --
uniform int entityId;
uniform int blockEntityId;
uniform vec4 entityColor;

// -- Depth buffers (Iris built-ins) --
uniform sampler2D depthtex0;
uniform sampler2D depthtex1;
uniform sampler2D depthtex2;

// -- Scene / GBuffer textures --
uniform sampler2D gtexture;       // block/entity albedo atlas
uniform ivec2 atlasSize;          // bound atlas dimensions in base-level texels
uniform sampler2D normals;        // LabPBR normal atlas (1x1 fallback = none)
uniform sampler2D specular;       // LabPBR specular atlas (1x1 fallback = none)
uniform sampler2D colortex0;      // deferred1 direct RGB + emission, then scene color
uniform sampler2D colortex1;      // GBuffer albedo sRGB / aux byte, then distant surface packet (normal, sky lightmap, material ID)
uniform sampler2D colortex2;      // Voxy capture color before deferred6, then water tangent normal XY, translucent sky lightmap and material ID
uniform sampler2D colortex3;      // direct demodulated temporal RGB mean
uniform sampler2D colortex4;      // geometric normal/lightmap main; weather alt
uniform sampler2D colortex5;      // TAA history; the deferred1 direct fragment writes the caustic BRDF to the opposite side
#if defined(OPAQUE_SSR) && OPAQUE_SSR_FILTER > 0
uniform usampler2D colortex6;     // packed 64-bit SSR metadata; integer texelFetch only
#endif // defined(OPAQUE_SSR) && OPAQUE_SSR_FILTER > 0
#if defined(GTAO)
uniform sampler2D colortex7;      // half-res RG16 AO/age/depth history
#endif // defined(GTAO)
uniform sampler2D colortex8;      // cloud history (flip pair)
uniform sampler2D colortex9;      // half-res unblurred temporal GI irradiance
uniform sampler2D colortex10;     // half-res GI receiver geometry and age
uniform sampler2D colortex11;     // opaque normal/material, then distant translucent color, then fog transmittance in R
uniform sampler2D colortex12;     // native translucency through composite2, then DOF and bloom
#if defined(VOXY_ACTIVE)
uniform sampler2D colortex13;     // Voxy translucent capture metadata (RG8; expires after deferred6)
#endif // defined(VOXY_ACTIVE)
#if defined(VOLUMETRIC_CLOUDS)
uniform sampler2D colortex14;     // cloud age in frames, 255 marks no data
#endif // defined(VOLUMETRIC_CLOUDS)

// -- Shadow bindings and transforms --
uniform mat4 shadowModelView;
uniform mat4 shadowModelViewInverse;
uniform mat4 shadowProjection;
uniform sampler2D shadowtex0;       // raw depth (texelFetch / B-spline)
uniform sampler2DShadow shadowtex1; // hardware PCF comparison
uniform sampler2D shadowcolor0;    // RSM: companded AP1 RGB565 diffuse reflectance + oct8 shadow-view normal

// ==========================================================================
// Custom uniforms (declared in shaders.properties)
// ==========================================================================

// -- Custom textures (customTexture bindings) --
uniform sampler2D utex_plant_wind;            // 64x64 RGBA16F: grass/canopy XZ drag response
uniform sampler2D utex_starmap;               // star map (LogLuv32 RGBA8)
uniform sampler2D utex_starmap_lowres;        // box-filtered Milky Way glow map (LogLuv32 RGBA8)
uniform sampler2D utex_end_sky;
uniform sampler2D utex_end_sky_lowres;
uniform sampler2D utex_end_transmittance;      // End transmittance LUT (four-band 450/510/580/650 nm)
uniform sampler2D utex_end_mslut;               // End environment-illuminated multiscatter LUT (32x32 RGBA16F, four-band 450/510/580/650 nm)
uniform sampler2D utex_tslut;                 // atmosphere transmittance LUT (four-band 450/510/580/650 nm)
uniform sampler2D utex_mslut;                 // atmosphere multiscatter LUT (four-band 450/510/580/650 nm)
uniform sampler2D utex_water_worley_fbm;     // R8, 256x256: puddle mask and water/caustic warp
uniform sampler2D utex_mother_river;         // selected periodic 128x128 R8 wave height basis
uniform sampler2D utex_mother_river_slope;   // selected periodic 128x128 RG8 mother UV slopes
uniform sampler2D utex_cloud_distribution_tex; // cloud coverage atlas (R8, 1024x1024)
uniform sampler3D utex_cloud_billows; // R8, 128x128x32, periodic XZ and normalized layer height
uniform sampler3D utex_cloud_erosion; // R8, 96^3, periodic
#if defined(CIRRUS)
uniform sampler2D utex_cirrus_body;  // base-only R8, 1024x1024, bilinear/repeat
uniform sampler2D utex_cirrus_noise; // base-only R8, 128x128, bilinear/repeat
#endif // defined(CIRRUS)
uniform sampler3D utex_stbn_scalar;           // 128x128x64 STBN volume
uniform sampler3D utex_caustics;              // baked water caustics volume
uniform sampler2D utex_godray_caustics;       // RG8: adjacent frames of linear caustic irradiance / 2
uniform sampler3D utex_rain_ripples;          // periodic linear XZ slopes (RG8, 256x256x64)
#ifdef INFO_EASTER_EGG
uniform sampler2D utex_easter_egg_watermark;  // 240x94 RGBA8: corner mascot, wordmark and credit lockup
#endif // INFO_EASTER_EGG

// -- Custom images (image bindings; sampler side) --
#if defined(EPIPOLAR_ACTIVE)
uniform sampler2D usam_epipolar_endpoints; // slice endpoints, composite1 compute -> composite2
uniform sampler2D usam_epipolar_term; // RGBA16F: air E or underwater additive radiance in RGB, viewZ in A
#endif // defined(EPIPOLAR_ACTIVE)
uniform sampler2D usam_skylut;        // sky view LUT (128x128 RGBA16F, linear AP1 RGB)
uniform sampler2D usam_sky_radiance;  // environment LUT (256x256 RGBA16F, linear AP1 RGB)
#if defined(SSR_DEPTH_ACTIVE)
uniform sampler2D usam_ssr_depth;     // normalized log view depth (R16), top code = sky
#endif // defined(SSR_DEPTH_ACTIVE)
#if defined(VOLUMETRIC_CLOUDS)
uniform sampler2D usam_clouds_current; // current scattering, transmittance and traced flag
#endif // defined(VOLUMETRIC_CLOUDS)

// -- Camera and screen --
uniform vec2 u_screen_res;
uniform vec2 u_view_pixel_size;    // 1 / (viewWidth, viewHeight)
uniform vec2 u_bloom_max_uv;       // last texel center of the ceil-sized half-resolution tile
uniform vec2 u_render_res;         // active pre-TAA scene rectangle, integer pixels
uniform vec2 u_render_pixel_size;  // 1 / u_render_res (projection UVs)
uniform vec2 u_render_scale;       // u_render_res / display allocation size
uniform float u_cam_altitude;      // camera altitude in km (cloud shell / sky LUT)

// -- Status fog --
uniform vec3 u_status_fog_color; // scene-linear AP1 mix target
uniform vec3 u_status_fog_curve; // transmission bias, exponential weight, negative extinction (m^-1)

// -- Light directions --
uniform vec3 u_world_light_dir;   // active light direction, world space; read via WorldLightDir()
// shaders.properties builds u_world_sun_dir normalized, so consumers may treat
// it as unit without re-normalizing per pixel.
uniform vec3 u_world_sun_dir;     // sun direction only (LUT / SH reference frame)

// -- Temporal jitter --
uniform vec2 u_taa_offset;        // NDC jitter applied by opaque GBuffer vertices
uniform vec2 u_taa_offset_previous; // previous frame's NDC jitter for scene-grid history

// -- Weather and biome weights --
uniform float u_rain_strength; // CPU-smoothed rainStrength, [0, 1]
uniform float u_thunder_strength; // CPU-smoothed thunderStrength, [0, 1]
uniform float u_rain_biome; // smoothed rain eligibility of the camera biome, [0, 1]
uniform float u_rain_ripple_time_uv; // CPU-corrected volume Z, including half-texel alignment
uniform float u_rain_ripple_gain; // CPU-fitted subframe slope gain, [1, 1.534]
#if defined(WORLD_NETHER)
uniform vec4 u_nether_biome_weights;
#endif // defined(WORLD_NETHER)

// -- Held item light --
#if defined(HELD_ITEM_LIGHT)
uniform vec3 u_held_light_color; // scene-linear AP1, main plus offhand sum; zero when both hands are dark
uniform float u_held_light_radius_m; // reach of the brighter hand in m; 1.0 when both hands are dark
uniform bool u_held_light_active; // true when either hand emits held-item light; false skips the term
#endif // defined(HELD_ITEM_LIGHT)

// -- Frame-constant derives (shaders.properties) --
uniform vec3 u_camera_delta;      // cameraPosition - previousCameraPosition
uniform bool u_cloud_history_static;
uniform vec3 u_eye_world_pos;     // gbufferModelViewInverse[3].xyz
uniform vec3 u_ssr_previous_to_view_x; // rows of R_current * transpose(R_previous)
uniform vec3 u_ssr_previous_to_view_y;
uniform vec3 u_ssr_previous_to_view_z;
uniform vec4 u_ssr_previous_delta_x; // rows of M_previous - M_current, + R_previous * camera_delta
uniform vec4 u_ssr_previous_delta_y;
uniform vec4 u_ssr_previous_delta_z;
uniform bool u_ssr_history_static; // identical camera/projection, independent of TAA
uniform float u_inv_clip_depth;   // min(native, DH, Voxy) inverse clip far depth
uniform float u_squared_depth_decode; // SQUARED_DEPTH_HALF_RCP_SQRT / u_inv_clip_depth, AO history only
uniform float u_clip_far_distance; // 1 / u_inv_clip_depth
uniform float u_epipolar_key_scale; // FP16-safe view-depth key scale
#if defined(SSR_DEPTH_ACTIVE)
uniform float u_ssr_depth_log2_near; // log2(max(native, DH, Voxy) inverse clip near depth)
uniform float u_ssr_depth_encode_scale; // 1 / log2(unified clip far / near)
uniform float u_ssr_depth_decode_scale; // (65535 / 65534) * log2(unified clip far / near)
#endif // defined(SSR_DEPTH_ACTIVE)
uniform float u_camera_radius_km;   // 6360.0 + u_cam_altitude
uniform float u_camera_radius_sq;   // u_camera_radius_km^2
uniform float u_sky_lut_horizon_theta; // asin(R / (R + alt)) - pi/2
uniform vec3 u_sky_lut_sun_dir;      // (0, sun.y, sqrt(1 - sun.y^2))
#if defined(VOLUMETRIC_CLOUDS)
// Frame coefficients of the below-layer air transport fit (shaders.properties).
uniform vec3 u_cloud_air_coef_one;
uniform vec3 u_cloud_air_coef_sc;
uniform vec3 u_cloud_air_coef_sc2;
uniform vec3 u_cloud_air_coef_sl;
uniform vec3 u_cloud_air_coef_ml;
uniform vec3 u_cloud_air_coef_h;
uniform vec3 u_cloud_air_coef_hsc;
uniform vec3 u_cloud_air_ext_base;
#endif // defined(VOLUMETRIC_CLOUDS)
#if defined(CIRRUS)
// Frame coefficients of the cirrus path air transmittance fit (shaders.properties).
uniform vec3 u_cirrus_air_coef0;
uniform vec3 u_cirrus_air_coef1;
uniform vec3 u_cirrus_air_coef2;
uniform vec3 u_cirrus_air_coef3;
#endif // defined(CIRRUS)
uniform vec2 u_cloud_absolute_km_offset; // cameraPosition.xz * 0.001
#if CLOUD_RECONSTRUCTION_MODE == 1 && CLOUD_TEMPORAL_UPSCALING > 1
uniform vec2 u_cloud_checkerboard_offset;
#endif // CLOUD_RECONSTRUCTION_MODE == 1 && CLOUD_TEMPORAL_UPSCALING > 1
uniform vec2 u_r2_offset;             // R2 sub-pixel offset for frameCounter
uniform float u_water_skylight;       // clamp(eyeBrightness.y / 240, 0, 1)
uniform float u_water_light_path;     // 1 / max(refracted.y, 1e-3)
uniform vec3 u_water_ambient_transmittance; // scene-linear AP1 ambient attenuation
uniform float u_water_wetness_gain;   // 1 - wetness * 0.6
uniform float u_eye_sky_access;       // SkyLightFromLm(eyeBrightness.y / 240)
uniform vec3 u_view_light_dir;        // gbufferModelView * u_world_light_dir; read via ViewLightDir()
uniform vec3 u_view_sun_dir;          // gbufferModelView * u_world_sun_dir
uniform vec3 u_shadow_light_dir;      // shadowModelView * u_world_light_dir
uniform float u_light_disc_radius;    // sun or moon disc radius
uniform float u_star_night_fade;
uniform float u_wetness_weight;       // smooth(0, u_rain_strength, 10) * u_rain_biome
uniform float u_rain_weight;          // u_rain_strength * u_rain_biome
uniform float u_plant_weather_gain;   // 1 + 0.65 * u_rain_strength
uniform vec2 u_plant_wind_time;       // frameTimeCounter * (3.2, 2.4)
uniform float u_caustic_time;         // fract(frameTimeCounter * 0.25)
uniform vec3 u_godray_caustic_atlas;  // XY: tile origin, Z: time blend
uniform vec2 u_caustic_advection;     // frameTimeCounter * (0.86140636021, 0.23905094417)
uniform vec2 u_sun_slope;             // sun.xz / max(sun.y, 0.02)
uniform float u_water_sun_height;     // smoothstep(0.02, 0.12, sun.y)
uniform float u_eye_height_m;         // absolute eye height (m)
uniform float u_airfog_day_weight;    // smoothstep(0, 0.25, sun.y)
uniform float u_airfog_twilight_weight; // smoothstep(-0.25, 0, sun.y)
uniform vec2 u_shadow_projection_xy;  // (SP[0].x, SP[1].y)
uniform float u_shadow_projection_z;  // SP[2].z
uniform float u_pixel_world_scale;    // max(P[1][1] * resY, 1)
uniform vec2 u_ao_half_res;           // max(floor(scene resolution / 2), 1)
uniform float u_star_cos_theta;       // star-map rotation cosine term
uniform float u_star_sin_theta;       // -sun.x

#endif // LIB_CONTRACT_UNIFORMS_GLSL
