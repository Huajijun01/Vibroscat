#ifndef LIB_WATER_TRANSLUCENT_SHADING_GLSL
#define LIB_WATER_TRANSLUCENT_SHADING_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/ssbo/sky_light_data.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/core/noise.glsl"
#include "/lib/core/render_scale.glsl"
#include "/lib/color/color_conversion.glsl"
#include "/lib/geometry/coordinates.glsl"
#include "/lib/geometry/scene_depth.glsl"
#include "/lib/lighting/brdf/brdf.glsl"
#include "/lib/lighting/lights/ambient_light.glsl"
#include "/lib/lighting/lights/held_item_light.glsl"
#include "/lib/lighting/lights/lightmap.glsl"
#include "/lib/lighting/lights/sunlight.glsl"
#include "/lib/material/alpha_test.glsl"
#include "/lib/material/material_decode.glsl"
#include "/lib/material/shading_normal.glsl"
#include "/lib/material/surface_material.glsl"
#include "/lib/material/surface_packing.glsl"
#include "/lib/material/translucent_skylight_noise.glsl"
#include "/lib/raytrace/reflection/reflection_environment.glsl"
#include "/lib/raytrace/ssr/ssr.glsl"
#include "/lib/water/fog.glsl"
#include "/lib/water/rain_ripples.glsl"
#include "/lib/water/warp.glsl"

// Smooth IOR 1.5 dielectric interface over a single-scatter thin sheet.
const float GLASS_F0 = 0.04;
// GGX alpha at the BRDF floor keeps the smooth surface's solar reflection sharp.
const float GLASS_SURFACE_ALPHA = 0.002;

#if WATER_SURFACE_QUALITY == 1
// Offline Phillips fit (R8 height, RG8 slope basis), height sigma ~0.18 m at gain 1.
// Fixed phases decorrelate sampling frames; translations approximate dispersion.
const int RIVER_TEX_LAYER_COUNT = 5;
const int RIVER_TEX_POM_LAYER_COUNT = 3;
const float RIVER_TEX_FREQ[5] = float[](0.013255621305, 0.029946960090, 0.066835916798, 0.128822849201, 0.234602063648);
const vec2 RIVER_TEX_VEL[5] = vec2[](vec2(0.052675630718, 0.014954379110),
    vec2(0.079174635396, 0.022477329601),
    vec2(0.118280909432, 0.033579428229),
    vec2(0.164212476339, 0.046619197384),
    vec2(0.221602989153, 0.062912110715));
const vec2 RIVER_TEX_ROT[5] = vec2[](vec2(1.000000000000, 0.000000000000),
    vec2(0.999825697382, 0.018670159444),
    vec2(0.998252386321, 0.059094612321),
    vec2(0.998313359606, 0.058055456519),
    vec2(0.998816676703, 0.048633798335));
const vec2 RIVER_TEX_PHASE[5] = vec2[](vec2(0.869876998442, 0.133983279604),
    vec2(0.215115153409, 0.025895432751),
    vec2(0.142706711576, 0.002183496120),
    vec2(0.315397575392, 0.596563910699),
    vec2(0.758387072897, 0.491125316131));
const float RIVER_TEX_AMP[5] = float[](1.175320385206, 0.494370417196, 0.209815698999, 0.091604803343, 0.041068472115);
const float RIVER_TEX_CENTER = 0.445920458027;
const float RIVER_TEX_POM_AMPLITUDE = RIVER_TEX_AMP[0] + RIVER_TEX_AMP[1] + RIVER_TEX_AMP[2];
const float RIVER_TEX_GAIN = WATER_LARGE_POM_HEIGHT;
const vec2 RIVER_SLOPE_MIN_UV = vec2(-22.704304827758, -13.275997465604);
const vec2 RIVER_SLOPE_RANGE_UV = vec2(44.459864590068, 24.353513033894);
#else
const int RIVER_TEX_LAYER_COUNT = 3;
// POM chases the two largest-energy layers.
const int RIVER_TEX_POM_LAYER_COUNT = 2;
// Offline Phillips fit: three affine frames reuse one periodic 128x128 height basis;
// compact bands fitted to a dense short-wave reference, dispersion-fitted advection.
const float RIVER_TEX_FREQ[3] = float[](0.062500000, 0.120122105, 0.226634028);
const vec2 RIVER_TEX_VEL[3] = vec2[](vec2(0.100904140, 0.033737910),
    vec2(0.139887994, 0.046772398),
    vec2(0.192146082, 0.064245206));
const vec2 RIVER_TEX_ROT[3] = vec2[](vec2(1.000000000, 0.000000000),
    vec2(0.999989316, 0.004622615),
    vec2(0.998649850, -0.051946867));
// Full-range height swing in m; subtract the baked mean (asymmetric crest/trough
// range, not centered at 0.5).
const float RIVER_TEX_AMP[3] = float[](0.131795961, 0.058332975, 0.022463026);
const float RIVER_TEX_CENTER = 0.440103036;

// Slopes baked as Fourier derivatives transformed by the inverse crest Jacobian.
const vec2 RIVER_SLOPE_MIN_UV = vec2(-22.964086615, -14.789986130);
const vec2 RIVER_SLOPE_RANGE_UV = vec2(52.728907765, 29.079023962);
const float RIVER_TEX_POM_AMPLITUDE = RIVER_TEX_AMP[0] + RIVER_TEX_AMP[1];
const float RIVER_TEX_GAIN = WATER_RIVER_GAIN;
#endif // WATER_SURFACE_QUALITY == 1

// Apply the warp once before POM so the march and final normal share it.
vec2 RiverTextureWarpPosition(vec2 xz) {
#if WATER_SURFACE_QUALITY == 1
    return xz;
#else
    return xz + WaterWarpOffset(xz);
#endif // WATER_SURFACE_QUALITY == 1
}

// One rotated, advected UV transform for the height and slope wave bases.
vec2 RiverTextureLayerUV(vec2 xz, float time, int layer) {
    vec2 rotation = RIVER_TEX_ROT[layer];
    vec2 uv = vec2(dot(rotation, xz), -rotation.y * xz.x + rotation.x * xz.y);
    uv = uv * RIVER_TEX_FREQ[layer] - RIVER_TEX_VEL[layer] * time;
#if WATER_SURFACE_QUALITY == 1
    uv += RIVER_TEX_PHASE[layer];
#endif // WATER_SURFACE_QUALITY == 1
    return uv;
}

float RiverTextureLayerHeight(vec2 xz, float time, int layer) {
    vec2 uv = RiverTextureLayerUV(xz, time, layer);
    return RIVER_TEX_AMP[layer] * RIVER_TEX_GAIN * (textureLod(utex_mother_river, uv, 0.0).r - RIVER_TEX_CENTER);
}

float RiverTexturePOMHeight(vec2 xz, float time) {
    float h = 0.0;
    for (int layer = 0; layer < RIVER_TEX_POM_LAYER_COUNT; ++layer) {
        h += RiverTextureLayerHeight(xz, time, layer);
    }
    return h;
}

vec3 RiverTextureNormal(vec2 xz, float time) {
    vec2 grad = vec2(0.0);
    for (int layer = 0; layer < RIVER_TEX_LAYER_COUNT; ++layer) {
        vec2 rotation = RIVER_TEX_ROT[layer];
        vec2 uv = RiverTextureLayerUV(xz, time, layer);
        vec2 slope = textureLod(utex_mother_river_slope, uv, 0.0).rg * RIVER_SLOPE_RANGE_UV + RIVER_SLOPE_MIN_UV;
        slope = Rotate2D(slope, rotation);
        grad += slope * (RIVER_TEX_AMP[layer] * RIVER_TEX_GAIN * RIVER_TEX_FREQ[layer]);
    }
    return normalize(vec3(-grad, 1.0));
}

// POM marches along world Y and applies only near the horizontal plane.
const float WATER_HORIZONTAL_FACE_MIN_Y = 0.5;

// Bounds both extrema of the selected POM field at every supported gain.
const float OCEAN_POM_MAX_DEPTH = RIVER_TEX_POM_AMPLITUDE * RIVER_TEX_GAIN * max(RIVER_TEX_CENTER, 1.0 - RIVER_TEX_CENTER);
const float OCEAN_POM_MAX_OFFSET = 2.0; // m, clamp grazing offsets
const float OCEAN_POM_MIN_SHIFT = 0.05; // m, skip invisible shifts

// First crossing of h(xz + d*dir) = d, scanning from the camera side; bumps
// displace toward the camera.
vec2 OceanPOMOffsetBisection(vec2 xz, vec3 view_world, float time) {
    if (view_world.y >= 0.0) {
        return xz; // underwater view
    }
    vec2 dir = view_world.xz / view_world.y;
    float dir_len = length(dir);
    float max_offset = dir_len * OCEAN_POM_MAX_DEPTH;
    if (max_offset < OCEAN_POM_MIN_SHIFT) {
        return xz;
    }
    if (max_offset > OCEAN_POM_MAX_OFFSET) {
        dir *= OCEAN_POM_MAX_OFFSET / max_offset;
    }

    float step_depth = 2.0 * OCEAN_POM_MAX_DEPTH / float(WATER_POM_COARSE_STEPS);
    float depth_a = OCEAN_POM_MAX_DEPTH;
    float height_a = RiverTexturePOMHeight(xz + dir * depth_a, time);
    for (int i = 1; i <= WATER_POM_COARSE_STEPS; ++i) {
        float depth_b = OCEAN_POM_MAX_DEPTH - step_depth * float(i);
        float height_b = RiverTexturePOMHeight(xz + dir * depth_b, time);
        if (height_a <= depth_a && height_b > depth_b) {
            for (int j = 0; j < WATER_POM_BISECT_STEPS; ++j) {
                float depth_m = 0.5 * (depth_a + depth_b);
                float height_m = RiverTexturePOMHeight(xz + dir * depth_m, time);
                if (height_m <= depth_m) {
                    depth_a = depth_m;
                    height_a = height_m;
                } else {
                    depth_b = depth_m;
                    height_b = height_m;
                }
            }
            float f_a = height_a - depth_a;
            float f_b = height_b - depth_b;
            float t = saturate(f_a / (f_a - f_b));
            return xz + dir * mix(depth_a, depth_b, t);
        }
        depth_a = depth_b;
        height_a = height_b;
    }
    return xz;
}

#if defined(DIM_OVERWORLD_OR_END)
// contract: condition-specific; the Overworld and End solar disc glint path only.
vec3 EvaluateSunDiscSpecular(float ndotv, float ndotl, vec3 view_to_eye_world, vec3 f0, float alpha) {
    float ldotv = dot(WorldLightDir(), view_to_eye_world);
    float ldoth = sqrt(max(1.0 + ldotv, 0.0) * 0.5);
    vec3 fresnel = FresnelSchlick(ldoth, f0);
    float ndoth2 = GetNdotHSquared(ndotl, ndotv, ldotv, LightDiscRadius());
    return fresnel * (DistributionGGXNdotH2(ndoth2, alpha)
        * VisibilitySmithGGXCorrelated(ndotv, ndotl, alpha));
}
#endif // defined(DIM_OVERWORLD_OR_END)

vec3 WaterFogCol(vec3 world_view_dir, vec3 ambient_col) {
    return FastWaterFogRadiance(ground_light.rgb, ambient_col, dot(world_view_dir, WorldLightDir()), u_water_skylight);
}

#if defined(DISTANT_SURFACE_ACTIVE)
#if defined(DIM_OVERWORLD_OR_END)
float DistantSunlightVisibility(vec3 surface_world_pos, vec3 normal_world, float sky_light) {
    bool in_shadow_map;
    vec3 shadow_proj = ProjectForwardShadowPosition(surface_world_pos, normal_world, in_shadow_map);
    return ForwardSunlightVisibility(surface_world_pos, sky_light, shadow_proj, in_shadow_map);
}
#endif // defined(DIM_OVERWORLD_OR_END)

vec4 PackDistantLayerColor(vec3 premultiplied_color, float opacity) {
    uint rg = packHalf2x16(premultiplied_color.rg);
    uint b = packHalf2x16(vec2(premultiplied_color.b, 0.0));
    return vec4(vec3(rg & 65535u, rg >> 16, b) * (1.0 / 65535.0), opacity);
}
#endif // defined(DISTANT_SURFACE_ACTIVE)

void ShadeTranslucentSurface(
        vec3 view_pos,
        vec3 surface_world_pos,
        vec3 world_view_dir,
        vec3 view_to_eye_world,
        bool is_water,
        bool is_glass,
        int translucent_id,
        vec4 surface_texcoord,
        vec4 surface_color,
#if defined(DISTANT_SURFACE_ACTIVE) || defined(DERIVATIVE_TBN_ACTIVE)
        vec3 translucent_normal_world,
#endif // defined(DISTANT_SURFACE_ACTIVE) || defined(DERIVATIVE_TBN_ACTIVE)
#if !defined(DISTANT_SURFACE_ACTIVE)
        vec3 ambient_input,
        int surface_flags,
#endif // !defined(DISTANT_SURFACE_ACTIVE)
#if !defined(DISTANT_SURFACE_ACTIVE) && defined(DIM_OVERWORLD_OR_END)
        vec3 shadow_proj_pos,
#endif // !defined(DISTANT_SURFACE_ACTIVE) && defined(DIM_OVERWORLD_OR_END)
#if !defined(DISTANT_SURFACE_ACTIVE) && defined(DERIVATIVE_TBN_ACTIVE)
        vec3 surface_world_dx,
        vec3 surface_world_dy,
        vec2 surface_uv_dx,
        vec2 surface_uv_dy,
#endif // !defined(DISTANT_SURFACE_ACTIVE) && defined(DERIVATIVE_TBN_ACTIVE)
#if !defined(DISTANT_SURFACE_ACTIVE) && !defined(DERIVATIVE_TBN_ACTIVE)
        vec3 world_normal,
#endif // !defined(DISTANT_SURFACE_ACTIVE) && !defined(DERIVATIVE_TBN_ACTIVE)
#if !defined(DISTANT_SURFACE_ACTIVE) && defined(WATER_SURFACE_TANGENT_ACTIVE)
        vec3 world_tangent,
#endif // !defined(DISTANT_SURFACE_ACTIVE) && defined(WATER_SURFACE_TANGENT_ACTIVE)
        out vec4 layer_color,
        out vec4 surface_data) {
#if defined(DISTANT_SURFACE_ACTIVE)
    vec3 ambient_col = vec3(0.0);
#else
    vec3 ambient_col = ambient_input;
#endif // defined(DISTANT_SURFACE_ACTIVE)
    // Water shades from the procedural wave field and never consumes the block texture.
    vec4 diffuse = vec4(0.0);
#if !defined(DISTANT_SURFACE_ACTIVE)
    if (!is_water) {
        diffuse = texture(gtexture, surface_texcoord.xy);
        diffuse.rgb = DecodeSRGBToScene(diffuse.rgb * surface_color.rgb);
    }
#endif // !defined(DISTANT_SURFACE_ACTIVE)

    if (!is_water && !is_glass) {
#if defined(DISTANT_SURFACE_ACTIVE)
        diffuse = vec4(DecodeSRGBToScene(surface_color.rgb), surface_color.a);
        ambient_col = AmbientLight(translucent_normal_world, vec3(1.0), surface_texcoord.w);
#else
        DiscardBelowAlphaTest(diffuse.a, 0.001);
#endif // defined(DISTANT_SURFACE_ACTIVE)
        // PBR_TEXTURES_ACTIVE gates the atlas read; a missing atlas resolves the neutral material.
        float material_roughness = 1.0;
        float material_selector = DefaultSpecularSelector();
#if !defined(DISTANT_SURFACE_ACTIVE) && defined(PBR_TEXTURES_ACTIVE)
        if (any(notEqual(textureSize(specular, 0), ivec2(1)))) {
            vec4 spec_tex = texture(specular, surface_texcoord.xy);
            vec3 spec_data = DecodeSpecularTexel(spec_tex);
            material_roughness = spec_data.r;
            material_selector = spec_data.g;
        }
#endif // !defined(DISTANT_SURFACE_ACTIVE) && defined(PBR_TEXTURES_ACTIVE)
        vec3 material_f0;
        float material_metalness;
        ResolveSurfaceMaterial(diffuse.rgb, material_selector, material_f0, material_metalness);
#if defined(DISTANT_SURFACE_ACTIVE) || defined(DERIVATIVE_TBN_ACTIVE)
        vec3 surface_normal_world = translucent_normal_world;
#else
        vec3 surface_normal_world = normalize(world_normal);
#endif // defined(DISTANT_SURFACE_ACTIVE) || defined(DERIVATIVE_TBN_ACTIVE)
        float ndotv = saturate(dot(surface_normal_world, view_to_eye_world));
        vec3 ambient_diffuse_color = EvaluateAmbientDiffuseColor(diffuse.rgb, material_metalness);
        vec3 metal_environment_fresnel = EvaluateEnvironmentFresnel(material_f0, material_roughness, material_metalness, ndotv);
        vec3 diffuse_and_fresnel = ambient_diffuse_color + metal_environment_fresnel;
        vec3 ambient_brdf = diffuse_and_fresnel * (1.0 / PI);
#if defined(DIM_OVERWORLD_OR_END)
        // Same BRDF configuration as deferred5 (shared BRDF helper).
        vec3 direct_lighting = EvaluateDirectBRDF(diffuse.rgb, material_f0, material_roughness, material_metalness,
            surface_normal_world, view_to_eye_world, WorldLightDir());
#if defined(DISTANT_SURFACE_ACTIVE)
        float shadow = DistantSunlightVisibility(surface_world_pos, surface_normal_world, surface_texcoord.w);
#else
        float shadow = ForwardSunlightVisibility(surface_world_pos, surface_texcoord.w, shadow_proj_pos, true);
#endif // defined(DISTANT_SURFACE_ACTIVE)
        vec3 lit = direct_lighting * ground_light.rgb * shadow + ambient_brdf * ambient_col;
#else
        // The Nether has no directional light; forward translucents keep the ambient and torch terms.
        vec3 lit = ambient_brdf * ambient_col;
#endif // defined(DIM_OVERWORLD_OR_END)
        lit += diffuse_and_fresnel * VANILLA_LIGHT_COLOR * BlockLightFromLm(surface_texcoord.z);
#if defined(DISTANT_SURFACE_ACTIVE)
        layer_color = PackDistantLayerColor(lit * diffuse.a, diffuse.a);
#else
        layer_color = vec4(lit * diffuse.a, diffuse.a);
#endif // defined(DISTANT_SURFACE_ACTIVE)
        surface_data = PackTranslucentSurfaceData(translucent_id, surface_texcoord.w,
            TranslucentSkylightNoise(ivec2(gl_FragCoord.xy)));
        return;
    }

#if defined(DISTANT_SURFACE_ACTIVE)
    const bool is_thin_glass = false;
#else
    bool is_thin_glass = translucent_id == TRANSLUCENT_ID_CLEAR_GLASS
        || translucent_id == TRANSLUCENT_ID_TINTED_GLASS
        || translucent_id == TRANSLUCENT_ID_STAINED_GLASS;
#endif // defined(DISTANT_SURFACE_ACTIVE)
    vec2 refraction_normal_xy = vec2(0.0);
#if defined(DISTANT_SURFACE_ACTIVE)
    vec3 current_normal_world = translucent_normal_world;
    vec3 geo_n_world = translucent_normal_world;
#else
#if defined(DERIVATIVE_TBN_ACTIVE)
    vec3 current_normal_world = translucent_normal_world;
#else
    vec3 current_normal_world = world_normal;
#endif // defined(DERIVATIVE_TBN_ACTIVE)
#endif // defined(DISTANT_SURFACE_ACTIVE)
    if (is_thin_glass && dot(current_normal_world, view_to_eye_world) < 0.0) {
        current_normal_world = -current_normal_world;
    }
    if (is_water) {
#if !defined(DISTANT_SURFACE_ACTIVE)
#if defined(DERIVATIVE_TBN_ACTIVE)
        vec3 geo_n_world = translucent_normal_world;
#else
        vec3 geo_n_world = normalize(world_normal);
#endif // defined(DERIVATIVE_TBN_ACTIVE)
#endif // !defined(DISTANT_SURFACE_ACTIVE)
#if defined(DISTANT_SURFACE_ACTIVE)
        if (isEyeInWater == 1) {
            ambient_col = AmbientLight(geo_n_world, vec3(1.0), surface_texcoord.w);
        }
#endif // defined(DISTANT_SURFACE_ACTIVE)
#if WATER_NORMAL_ENABLED
        bool horizontal_face = abs(geo_n_world.y) > WATER_HORIZONTAL_FACE_MIN_Y;
        vec2 wave_absolute_xz = RiverTextureWarpPosition((surface_world_pos + cameraPosition).xz);
#ifdef WATER_POM
        if (horizontal_face) {
            wave_absolute_xz = OceanPOMOffsetBisection(wave_absolute_xz, world_view_dir, frameTimeCounter);
        }
#endif // WATER_POM
        vec3 wave_normal_tangent = RiverTextureNormal(wave_absolute_xz, frameTimeCounter);
        refraction_normal_xy = wave_normal_tangent.xy;
        if (horizontal_face) {
#if defined(WORLD_OVERWORLD) && defined(RAIN_WETNESS) && defined(RAIN_RIPPLES)
            if (u_rain_weight > 0.001 && RAIN_RIPPLE_STRENGTH > 0.0 && geo_n_world.y > WATER_HORIZONTAL_FACE_MIN_Y) {
                float ripple_weight = u_rain_weight * RAIN_RIPPLE_STRENGTH * smoothstep(15.0 / 16.0, 1.0, surface_texcoord.w);
                if (ripple_weight > 0.001) {
                    vec2 slope = SampleRainRippleSlope(surface_world_pos.xz) * ripple_weight;
                    wave_normal_tangent.xy += slope * wave_normal_tangent.z;
                    refraction_normal_xy = normalize(wave_normal_tangent).xy;
                }
            }
#endif // defined(WORLD_OVERWORLD) && defined(RAIN_WETNESS) && defined(RAIN_RIPPLES)
            // Keep the horizontal basis aligned to the wave field until the underwater inversion.
            vec3 wave_up_world = geo_n_world * sign(geo_n_world.y);
            vec3 wave_bitangent_world = normalize(cross(vec3(1.0, 0.0, 0.0), wave_up_world));
            vec3 wave_tangent_world = cross(wave_up_world, wave_bitangent_world);
            mat3 wave_basis = mat3(wave_tangent_world, wave_bitangent_world, wave_up_world);
            current_normal_world = normalize(wave_basis * wave_normal_tangent);
        } else {
#if defined(DISTANT_SURFACE_ACTIVE)
            current_normal_world = geo_n_world;
            refraction_normal_xy = vec2(0.0);
#elif defined(DERIVATIVE_TBN_ACTIVE)
            mat3 face_basis = ComputeDerivativeTangentBasisWorld(
                surface_world_dx, surface_world_dy, surface_uv_dx, surface_uv_dy, translucent_normal_world);
            current_normal_world = normalize(face_basis * wave_normal_tangent);
#elif defined(WATER_SURFACE_TANGENT_ACTIVE)
            float tangent_handedness = (surface_flags & 4) != 0 ? -1.0 : 1.0;
            vec3 bitangent_world = cross(world_tangent, geo_n_world) * tangent_handedness;
            mat3 face_basis = mat3(world_tangent, bitangent_world, geo_n_world);
            current_normal_world = normalize(face_basis * wave_normal_tangent);
#else
            current_normal_world = geo_n_world; // no tangent attribute: flat side face
            refraction_normal_xy = vec2(0.0);
#endif // defined(DISTANT_SURFACE_ACTIVE)
        }
#endif // WATER_NORMAL_ENABLED
        if (isEyeInWater == 1) {
            // Lighting and Snell coverage follow the visible side of the surface.
            current_normal_world = -current_normal_world;
        }
        float grazing_blend = (1.0 - Pow4(dot(view_to_eye_world, geo_n_world))) * 0.7;
        current_normal_world = normalize(mix(current_normal_world, geo_n_world, grazing_blend));
        refraction_normal_xy *= 1.0 - grazing_blend;
    }

    float glass_material_ao = 1.0;
#if !defined(DISTANT_SURFACE_ACTIVE)
#if defined(PBR_TEXTURES_ACTIVE)
    if (is_glass && !is_thin_glass && any(notEqual(textureSize(normals, 0), ivec2(1)))) {
        vec4 glass_normal_tex = texture(normals, surface_texcoord.xy);
        vec3 glass_ts_normal = DecodeMaterialNormal(glass_normal_tex.rgb);
#if defined(DERIVATIVE_TBN_ACTIVE)
        mat3 glass_derivative_basis = ComputeDerivativeTangentBasisWorld(
            surface_world_dx, surface_world_dy, surface_uv_dx, surface_uv_dy, translucent_normal_world);
        vec3 glass_shading_normal_world = normalize(glass_derivative_basis * glass_ts_normal);
        current_normal_world = SoftClampShadingNormalToView(glass_shading_normal_world, view_to_eye_world);
#elif defined(WATER_SURFACE_TANGENT_ACTIVE)
        vec3 glass_geo_normal_world = normalize(world_normal);
        float glass_tangent_handedness = (surface_flags & 4) != 0 ? -1.0 : 1.0;
        vec3 glass_bitangent_world = cross(world_tangent, glass_geo_normal_world) * glass_tangent_handedness;
        mat3 glass_tbn = mat3(world_tangent, glass_bitangent_world, glass_geo_normal_world);
        vec3 glass_shading_normal_world = normalize(glass_tbn * glass_ts_normal);
        current_normal_world = SoftClampShadingNormalToView(glass_shading_normal_world, view_to_eye_world);
#endif // defined(DERIVATIVE_TBN_ACTIVE)
#if MATERIAL_FORMAT == 0
        glass_material_ao = glass_normal_tex.b;
#endif // MATERIAL_FORMAT == 0
    }
#endif // defined(PBR_TEXTURES_ACTIVE)
#endif // !defined(DISTANT_SURFACE_ACTIVE)

    if (is_water) {
        // Keep the shading normal above the eye-direction horizon.
        float water_ndotv = dot(current_normal_world, view_to_eye_world);
        if (water_ndotv < 0.0) {
            const float horizon_ndotv = 1.0e-4;
            current_normal_world = normalize(current_normal_world + view_to_eye_world * (horizon_ndotv - water_ndotv));
        }
    }

    // Zero fill is never consumed (read only behind trace_hit); it silences NVIDIA C7050 at pipeline link.
    vec3 trace_pos = vec3(0.0);
    bool trace_hit = false;
    bool trace_hit_sky = false;
    vec3 reflect_dir_world = reflect(world_view_dir, current_normal_world);

#ifdef WATER_SSR
    // The SSR march is a screen-space trace and keeps its view-space direction.
    // Smooth glass uses a fixed mid-step start; water and ice keep the STBN dither.
    float dither = 0.5;
    if (!is_thin_glass) {
#ifdef TAA
        dither = SampleSTBN(ivec2(gl_FragCoord.xy), STBNFrame());
#else
        dither = SampleSTBN(ivec2(gl_FragCoord.xy), 0);
#endif // TAA
    }
    vec3 reflect_dir_view = normalize(mat3(gbufferModelView) * reflect_dir_world);
    TraceSSR(view_pos, reflect_dir_view, dither, WATER_SSR_STEPS, false, trace_pos, trace_hit, trace_hit_sky);
#endif // WATER_SSR

    vec3 prev_coord = vec3(0.0);
    bool history_hit = false;
    if (frameCounter > 0 && trace_hit && ScreenUVInside(trace_pos.xy)) {
        // Hand over the hit pixel must not contribute its color; sky hits keep
        // the far-plane reprojection depth so nearer current-frame water is skipped.
#if defined(DISTANT_SCENE_ACTIVE)
        vec2 hit_scene_uv = trace_pos.xy;
#if defined(TAAU_ACTIVE)
        hit_scene_uv = SceneTextureUV(hit_scene_uv);
#endif // defined(TAAU_ACTIVE)
        bool hit_is_distant;
        bool hit_is_sky;
        // Match the pre-translucent SSR trace. A coarse hit can fall on sky at full resolution.
        float hit_scene_depth = FetchSolidSceneDepthUV(hit_scene_uv, hit_is_distant, hit_is_sky);
        if (hit_is_distant || !IsHandDepth(hit_scene_depth)) {
            if (!trace_hit_sky && !hit_is_sky) {
                trace_pos.z = SceneInverseViewDepth(hit_scene_depth, hit_is_distant);
            }
            prev_coord = SSRHitToPrevious(trace_pos, true);
            history_hit = ScreenUVInside(prev_coord.xy);
        }
#else
#if defined(TAAU_ACTIVE)
        float hit_scene_depth = textureLod(depthtex0, SceneTextureUV(trace_pos.xy), 0.0).x;
#else
        float hit_scene_depth = textureLod(depthtex0, trace_pos.xy, 0.0).x;
#endif // defined(TAAU_ACTIVE)
        float trace_scene_depth = trace_hit_sky ? trace_pos.z : hit_scene_depth;
        if (hit_scene_depth >= HAND_SCREEN_DEPTH_THRESHOLD) {
            prev_coord = ToPrevious(vec3(trace_pos.xy, trace_scene_depth));
            history_hit = ScreenUVInside(prev_coord.xy);
        }
#endif // defined(DISTANT_SCENE_ACTIVE)
    }

    vec3 reflect_color;
    if (history_hit) {
        reflect_color = textureLod(colortex5, prev_coord.xy, 0.0).rgb;
    } else if (isEyeInWater == 1) {
        reflect_color = WaterFogCol(world_view_dir, ambient_col);
    } else {
        reflect_color = SampleReflectionEnvironment(reflect_dir_world, surface_texcoord.w);
    }
#if defined(DIM_OVERWORLD_OR_END)
    bool sun_glint_allowed = !(history_hit && !trace_hit_sky);
#endif // defined(DIM_OVERWORLD_OR_END)
    float ndotv = saturate(dot(current_normal_world, view_to_eye_world));

#if !defined(DISTANT_SURFACE_ACTIVE)
    if (is_thin_glass) {
        float glass_fresnel = FresnelSchlick(ndotv, vec3(GLASS_F0)).r;

        float glass_transmittance = exp(-GLASS_OPTICAL_DEPTH * diffuse.a);
        vec3 glass_tint = saturate(diffuse.rgb);
        vec3 glass_scatter = glass_tint * (1.0 - glass_transmittance);

        vec3 glass_illumination = AmbientLight(current_normal_world, vec3(1.0), surface_texcoord.w) * (1.0 / PI)
            + VANILLA_LIGHT_COLOR * BlockLightFromLm(surface_texcoord.z);
#if defined(HELD_ITEM_LIGHT)
        glass_illumination += HeldItemLight(current_normal_world, surface_world_pos);
#endif // defined(HELD_ITEM_LIGHT)

        vec3 glass_sun_glint = vec3(0.0);
#if defined(DIM_OVERWORLD_OR_END)
        float glass_sun_shadow = ForwardSunlightVisibility(surface_world_pos, surface_texcoord.w, shadow_proj_pos, true);
        if (glass_sun_shadow > 0.0) {
            vec3 glass_sun_light = ground_light.rgb * glass_sun_shadow;
            float glass_ndotl = dot(current_normal_world, WorldLightDir());
            // Thin layers scatter sunlight from either face.
            glass_illumination += glass_sun_light * (abs(glass_ndotl) * (1.0 / PI));
            float glass_ndotl_positive = saturate(glass_ndotl);
            if (glass_ndotl_positive > 1e-4 && sun_glint_allowed) {
                vec3 glass_sun_specular = EvaluateSunDiscSpecular(ndotv, glass_ndotl_positive, view_to_eye_world,
                    vec3(GLASS_F0), GLASS_SURFACE_ALPHA);
                glass_sun_glint = glass_sun_light * glass_sun_specular * glass_ndotl_positive;
            }
        }
#endif // defined(DIM_OVERWORLD_OR_END)

        vec3 glass_layer_color = glass_fresnel * reflect_color + glass_sun_glint
            + (1.0 - glass_fresnel) * glass_scatter * glass_illumination;
        float glass_opacity = 1.0 - (1.0 - glass_fresnel) * glass_transmittance;
        layer_color = vec4(glass_layer_color, saturate(glass_opacity));
        surface_data = PackTranslucentSurfaceData(translucent_id, surface_texcoord.w,
            TranslucentSkylightNoise(ivec2(gl_FragCoord.xy)));
        return;
    }
#endif // !defined(DISTANT_SURFACE_ACTIVE)

#if defined(DISTANT_SURFACE_ACTIVE)
    vec3 base_color = vec3(0.0);
#else
    vec3 base_color = is_water ? vec3(0.0) : diffuse.rgb;
#endif // defined(DISTANT_SURFACE_ACTIVE)

    vec3 glass_glint_f0 = vec3(0.1);
    float glass_glint_alpha = 0.02;
    vec3 glass_surface_f0 = vec3(0.0);
    float glass_surface_metalness = 0.0;
#if !defined(DISTANT_SURFACE_ACTIVE)
#if defined(PBR_TEXTURES_ACTIVE)
    if (is_glass && any(notEqual(textureSize(specular, 0), ivec2(1)))) {
        vec4 glass_spec_tex = texture(specular, surface_texcoord.xy);
        vec3 glass_spec_data = DecodeSpecularTexel(glass_spec_tex);
        ResolveSurfaceMaterial(base_color, glass_spec_data.g, glass_surface_f0, glass_surface_metalness);
        glass_glint_f0 = glass_surface_f0;
        glass_glint_alpha = GgxAlpha(glass_spec_data.r);
    }
#endif // defined(PBR_TEXTURES_ACTIVE)
#endif // !defined(DISTANT_SURFACE_ACTIVE)

    vec3 sun_reflect = vec3(0.0);
#if defined(DIM_OVERWORLD_OR_END)
    // Glint is masked exactly when the history hit already reflects geometry (no double ground term);
    // the shadow fetch and the GGX chain feed only this term, so they ride the same mask.
    const float water_f0 = 0.04;
    const float sun_roughness = 0.02;
    vec3 sun_f0 = is_water ? vec3(water_f0) : glass_glint_f0;
    float sun_alpha = is_water ? sun_roughness : glass_glint_alpha;
    if (sun_glint_allowed) {
#if defined(DISTANT_SURFACE_ACTIVE)
        float shadow = DistantSunlightVisibility(surface_world_pos, geo_n_world, surface_texcoord.w);
#else
        float shadow = ForwardSunlightVisibility(surface_world_pos, surface_texcoord.w, shadow_proj_pos, true);
#endif // defined(DISTANT_SURFACE_ACTIVE)
        vec3 sun_light = ground_light.rgb * shadow;
        float ndotl = saturate(dot(current_normal_world, WorldLightDir()));
        vec3 sun_specular = vec3(0.0);
        if (ndotl > 1e-4) {
            // Schlick matches the exact unpolarized dielectric solve at normal incidence and grazing (<1%
            // relative above cos 0.93); disc radii reuse the rendered sky-disc constants from contract/settings.glsl.
            sun_specular = EvaluateSunDiscSpecular(ndotv, ndotl, view_to_eye_world, sun_f0, sun_alpha);
        }
        sun_reflect = sun_light * sun_specular * ndotl;
    }
#endif // defined(DIM_OVERWORLD_OR_END)

    float out_alpha;
    if (is_water) {
        if (isEyeInWater == 0) {
            out_alpha = Pow5(1.0 - ndotv) * 0.98 + 0.02;
        } else {
            float refracted_sq = saturate(1.7689 * (1.0 - ndotv * ndotv));
            float new_ndotv = sqrt(1.0 - refracted_sq);
            out_alpha = Pow5(1.0 - new_ndotv);
        }
    }
#if !defined(DISTANT_SURFACE_ACTIVE)
    else {
        out_alpha = Luminance(FresnelSchlick(ndotv, glass_surface_f0)) * (1.0 - diffuse.a) + diffuse.a;
    }
#endif // !defined(DISTANT_SURFACE_ACTIVE)

#if defined(DIM_OVERWORLD_OR_END)
    vec3 sky_reflect = reflect_color * out_alpha * surface_texcoord.w;
#else
    vec3 sky_reflect = reflect_color * out_alpha;
#endif // defined(DIM_OVERWORLD_OR_END)
#if defined(DISTANT_SURFACE_ACTIVE)
    vec3 env_reflect = vec3(0.0);
#else
    // ambient_col is cosine-convolved sky irradiance: the 1/PI is its Lambert E/pi conversion, else it reads pi times too bright.
    vec3 env_reflect = is_water ? vec3(0.0)
        : ambient_col * EvaluateDiffuseReflectance(base_color, glass_surface_f0, glass_surface_metalness)
            * (1.0 / PI) * glass_material_ao;
#endif // defined(DISTANT_SURFACE_ACTIVE)

    float out_alpha_saturated = saturate(out_alpha);
    vec3 comp_light = sun_reflect + sky_reflect + env_reflect * out_alpha_saturated;
#if defined(DISTANT_SURFACE_ACTIVE)
    layer_color = PackDistantLayerColor(comp_light, out_alpha_saturated);
#else
    layer_color = vec4(comp_light, out_alpha_saturated);
#endif // defined(DISTANT_SURFACE_ACTIVE)

    float skylight_noise = TranslucentSkylightNoise(ivec2(gl_FragCoord.xy));
    if (is_water) {
        surface_data = PackTranslucentWaterSurface(refraction_normal_xy, surface_texcoord.w, skylight_noise, translucent_id);
    }
#if !defined(DISTANT_SURFACE_ACTIVE)
    else {
        surface_data = PackTranslucentSurfaceData(translucent_id, surface_texcoord.w, skylight_noise);
    }
#endif // !defined(DISTANT_SURFACE_ACTIVE)
}

#endif // LIB_WATER_TRANSLUCENT_SHADING_GLSL
