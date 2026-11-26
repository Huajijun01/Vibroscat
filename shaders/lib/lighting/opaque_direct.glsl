#ifndef LIB_LIGHTING_OPAQUE_DIRECT_GLSL
#define LIB_LIGHTING_OPAQUE_DIRECT_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/contract/sky_light_data.glsl"
#include "/lib/core/coordinates.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/core/noise.glsl"
#include "/lib/cloud/shadow.glsl"
#include "/lib/lighting/brdf.glsl"
#include "/lib/lighting/lightmap.glsl"
#include "/lib/lighting/plant_subsurface.glsl"
#include "/lib/material/model.glsl"
#include "/lib/scattering/phase.glsl"
#include "/lib/core/render_scale.glsl"

// Ordinary opaque contact shadows; plant visibility uses the estimator below.
const float CONTACT_SHADOW_REACH_FRACTION = 0.07;
const float CONTACT_SHADOW_REACH_MIN_METERS = 0.12;
// Receiver normal offset: pixel world size * scale / light-facing cosine;
// grazing light needs the largest push-out.
const float CONTACT_SHADOW_NORMAL_BIAS_SCALE = 0.75;
// m/m slab growth: depth precision coarsens with distance.
const float CONTACT_SHADOW_THICKNESS_GROWTH_PER_METER = 0.0125;
float ContactShadowOcclusion(vec3 receiver_view, vec3 normal_view, float ndotl,
    float stbn_dither) {
    float receiver_distance = -receiver_view.z;

    float pixel_world_size = receiver_distance / u_pixel_world_scale;
    vec3 ray_origin = receiver_view + normal_view
        * (CONTACT_SHADOW_NORMAL_BIAS_SCALE * pixel_world_size / max(ndotl, 0.1));
    float minimum_gap = CONTACT_SHADOW_GAP_MIN_METERS;

    float thickness = CONTACT_SHADOW_THICKNESS
        + CONTACT_SHADOW_THICKNESS_GROWTH_PER_METER * receiver_distance;

    float march_distance = min(CONTACT_SHADOW_MAX_DISTANCE,
        max(CONTACT_SHADOW_REACH_MIN_METERS,
            CONTACT_SHADOW_REACH_FRACTION * receiver_distance));

    float step_count = float(CONTACT_SHADOW_STEPS);

    float stride = 1.0;
    float travelled = 0.0;
    float total_travel = travelled + step_count + 0.15 * step_count * (step_count - 1.0);
    float step_scale = march_distance / total_travel;
    float visibility = 1.0;

    // Projection is linear before the perspective divide: hoist the origin and
    // stride projections, then reconstruct clip XY per sample with one divide.
    vec4 clip_row_x = vec4(gbufferProjection[0][0], gbufferProjection[1][0],
        gbufferProjection[2][0], gbufferProjection[3][0]);
    vec4 clip_row_y = vec4(gbufferProjection[0][1], gbufferProjection[1][1],
        gbufferProjection[2][1], gbufferProjection[3][1]);
    vec3 ray_step = ViewLightDir() * step_scale;
    vec2 clip_origin = vec2(dot(clip_row_x, vec4(ray_origin, 1.0)),
        dot(clip_row_y, vec4(ray_origin, 1.0)));
    vec2 clip_step = vec2(dot(clip_row_x, vec4(ray_step, 0.0)),
        dot(clip_row_y, vec4(ray_step, 0.0)));
    // Batched for independent depth reads; stride updates stay ordered to
    // preserve sample positions.
    for (int i = 0; i < CONTACT_SHADOW_STEPS; i += 4) {
        vec4 sample_t;
        sample_t.x = travelled + stbn_dither * stride;
        travelled += stride;
        stride += 0.3;
        sample_t.y = travelled + stbn_dither * stride;
        travelled += stride;
        stride += 0.3;
        sample_t.z = travelled + stbn_dither * stride;
        travelled += stride;
        stride += 0.3;
        sample_t.w = travelled + stbn_dither * stride;
        travelled += stride;
        stride += 0.3;
        vec4 ray_depth = -(ray_origin.z + ray_step.z * sample_t);
        vec4 clip_w = max(ray_depth, vec4(0.05));
        vec4 sample_u = (clip_origin.x + clip_step.x * sample_t)
            / clip_w * 0.5 + 0.5;
        vec4 sample_v = (clip_origin.y + clip_step.y * sample_t)
            / clip_w * 0.5 + 0.5;
        vec4 edge_distance = min(min(sample_u, 1.0 - sample_u),
            min(sample_v, 1.0 - sample_v));
        bvec4 valid = bvec4(
            i + 0 < CONTACT_SHADOW_STEPS && ray_depth.x >= 0.05 && edge_distance.x >= 0.0,
            i + 1 < CONTACT_SHADOW_STEPS && ray_depth.y >= 0.05 && edge_distance.y >= 0.0,
            i + 2 < CONTACT_SHADOW_STEPS && ray_depth.z >= 0.05 && edge_distance.z >= 0.0,
            i + 3 < CONTACT_SHADOW_STEPS && ray_depth.w >= 0.05 && edge_distance.w >= 0.0
        );
        valid.y = valid.x && valid.y;
        valid.z = valid.y && valid.z;
        valid.w = valid.z && valid.w;
        if (!valid.x) break;
        // deferred1 precedes translucency: depthtex0 == depthtex1 for opaque/hand
        // depth here, so reuse depthtex0 instead of a second depth texture.
        vec2 sample_uv_0 = vec2(sample_u.x, sample_v.x);
        vec2 sample_uv_1 = vec2(sample_u.y, sample_v.y);
        vec2 sample_uv_2 = vec2(sample_u.z, sample_v.z);
        vec2 sample_uv_3 = vec2(sample_u.w, sample_v.w);
#if defined(TAAU_ACTIVE)
        sample_uv_0 = SceneTextureUV(sample_uv_0);
        sample_uv_1 = SceneTextureUV(sample_uv_1);
        sample_uv_2 = SceneTextureUV(sample_uv_2);
        sample_uv_3 = SceneTextureUV(sample_uv_3);
#endif
#if CONTACT_SHADOW_STEPS % 4 == 0
        vec4 sample_z = vec4(
            textureLod(depthtex0, sample_uv_0, 0.0).r,
            textureLod(depthtex0, sample_uv_1, 0.0).r,
            textureLod(depthtex0, sample_uv_2, 0.0).r,
            textureLod(depthtex0, sample_uv_3, 0.0).r);
#else
        // The six-step option has only two samples in its final batch.
        vec4 sample_z = vec4(
            textureLod(depthtex0, sample_uv_0, 0.0).r,
            textureLod(depthtex0, sample_uv_1, 0.0).r,
            1.0, 1.0);
        if (i + 2 < CONTACT_SHADOW_STEPS) {
            sample_z.z = textureLod(depthtex0, sample_uv_2, 0.0).r;
            sample_z.w = textureLod(depthtex0, sample_uv_3, 0.0).r;
        }
#endif
        // The slab comparison is precision-sensitive; do not reassociate.
        vec4 sample_linear = 1.0 / ((sample_z * 2.0 - 1.0) * gbufferProjectionInverse[2][3]
            + gbufferProjectionInverse[3][3]);
        vec4 gap = ray_depth - sample_linear;
        bvec4 hit = bvec4(
            valid.x && gap.x > minimum_gap && gap.x < thickness,
            valid.y && gap.y > minimum_gap && gap.y < thickness,
            valid.z && gap.z > minimum_gap && gap.z < thickness,
            valid.w && gap.w > minimum_gap && gap.w < thickness
        );
        visibility *= (1.0 - float(hit.x)) * (1.0 - float(hit.y))
            * (1.0 - float(hit.z)) * (1.0 - float(hit.w));
        if (visibility < 0.015 || !valid.w) break;
    }
    return visibility;
}

// Percentage-Closer Soft Shadows: R. Fernando, "Percentage-closer soft
// shadows", SIGGRAPH 2005. Blocker search (shadowtex0), PCF on shadowtex1.

// Golden-angle rotation; const-initializer trig folds at compile time.
const mat2 SHADOW_DISK_STEP = mat2(cos(2.39996323), sin(2.39996323),
    -sin(2.39996323), cos(2.39996323));

// Advances the Vogel disk: radius_sq walks (i+0.5)/count in squared units for
// equal annulus area.
vec2 ShadowDiskOffset(inout vec2 dir, inout float radius_sq, float inv_count) {
    vec2 offset = (radius_sq * inversesqrt(radius_sq)) * dir;
    dir = SHADOW_DISK_STEP * dir;
    radius_sq += inv_count;
    return offset;
}

// Local texel -> undistorted clip scale, for PCF sample budgeting only;
// physical radii stay in world meters.
vec2 ShadowFilterTexelScale(vec3 clip_pos) {
    // uv = clip / (2*factor) + 0.5, factor = (1-D) + D*|clip|; the local
    // derivative inverts to 2*factor^2/(1-D) clip units per UV unit.
    vec2 factor = GetDistortFactor(clip_pos.xy);
    return 2.0 * factor * factor / (1.0 - DISTORT_FACTOR) / real_shadow_map_resolution;
}

// Depth gradient per undistorted clip XY, from the shadow-view plane
// n.x*dx + n.y*dy + n.z*dz = 0; sign preserved for two-sided foliage.
vec2 ShadowReceiverGradient(vec3 normal_world) {
    vec3 normal_shadow = WorldNormalToShadowView(normal_world);
    float normal_z = normal_shadow.z < 0.0
        ? min(normal_shadow.z, -0.05) : max(normal_shadow.z, 0.05);
    return (-0.5 * SHADOW_DEPTH_SCALE * shadowProjection[2].z) * normal_shadow.xy
        / (normal_z * u_shadow_projection_xy);
}

// Max depth decrease across the texel footprint: inverting the distortion map
// gives the exact outward span for r texels; pass the disk's largest |clip|.
float ShadowReceiverBias(vec2 clip_extent, vec2 depth_gradient, float texel_radius) {
    vec2 factor = GetDistortFactor(clip_extent);
    vec2 clip_span = 2.0 * texel_radius * factor * factor
        / ((1.0 - DISTORT_FACTOR) * real_shadow_map_resolution
        - 2.0 * texel_radius * DISTORT_FACTOR * factor);
    // 1 cm covers reconstruction/rasterization mismatch; 2*24-bit depth steps
    // cover storage/comparison rounding. Not a triangle-interpolation bound.
    const float RESIDUAL_BIAS_M = 0.01;
    const float DEPTH_ROUNDING_BIAS = 2.0 / 16777216.0;
    return dot(abs(depth_gradient), clip_span)
        + ShadowDepthGapFromWorld(RESIDUAL_BIAS_M) + DEPTH_ROUNDING_BIAS;
}

// dir is the tap-0 disk direction; the walk is local to this call.
bool ShadowFindBlocker(vec3 sp, vec3 clip_pos, vec2 projection_scale, vec2 depth_gradient,
    vec2 dir, int blocker_steps, out float blocker_depth) {
    // Convex corners project small false depth deltas; require a world-space
    // gap before counting a blocker (no corner darkening).
    float blocker_bias = ShadowDepthGapFromWorld(SHADOW_BLOCKER_DEPTH_TOLERANCE_M);
    vec2 blocker_offset_scale = SHADOW_BLOCKER_SEARCH_RADIUS * projection_scale;
    // Nearest depth fetches leave at most half a texel unresolved per axis.
    blocker_bias += ShadowReceiverBias(abs(clip_pos.xy) + blocker_offset_scale, depth_gradient, 0.5);

    // The gap is divided by the tap count, not the occluder count: one stray
    // occluder cannot widen the penumbra to its full depth gap alone.
    float delta_sum = 0.0;
    float weight_sum = 0.0;
    ivec2 shadow_size = ivec2(shadowMapResolution);
    vec2 shadow_size_f = vec2(shadow_size);
    float inv_steps = 1.0 / float(blocker_steps);
    float radius_sq = 0.5 * inv_steps;
    for (int i = 0; i < blocker_steps; ++i) {
        vec2 offset = blocker_offset_scale * ShadowDiskOffset(dir, radius_sq, inv_steps);
        vec2 uv = DistortShadowClip(clip_pos.xy + offset);
        ivec2 sample_texel = clamp(ivec2(uv * shadow_size_f), ivec2(0), shadow_size - 1);
        float shadow_depth = texelFetch(shadowtex0, sample_texel, 0).x;
        // Transport each blocker to the receiver plane first; slopes must not
        // become penumbrae.
        shadow_depth -= dot(depth_gradient, offset);
        float w = step(shadow_depth, sp.z - blocker_bias);
        delta_sum += w * (sp.z - shadow_depth);
        weight_sum += w;
    }

    if (weight_sum < 0.5) {
        blocker_depth = 0.0;
        return false;
    }
    blocker_depth = sp.z - delta_sum * inv_steps;
    return true;
}

// LOW-tier filter (SHADOW_PCSS off): single hardware-bilinear PCF lookup, no
// blocker search. sp is unbiased protected shadow UV/depth in [0,1]^3.
float ShadowFilterHardwarePCF(vec3 sp, vec3 clip_pos, vec2 depth_gradient) {
    // The caller (deferred_shading) gates sp into [0,1]^3 before calling.
    sp.z -= ShadowReceiverBias(abs(clip_pos.xy), depth_gradient, 1.0);
    return textureLod(shadowtex1, sp, 0.0);
}

// Plants keep their full sample budget and a small class-based cutout footprint.
float ShadowFilterPCSS(vec3 sp, vec3 clip_pos, vec2 depth_gradient, float stbn_dither,
    bool plant_receiver, float ndotl, float footprint_radius_m, out float sss_depth) {
    float angle = stbn_dither * TAU;
    vec2 dir = vec2(cos(angle), sin(angle));
    vec2 projection_scale = abs(u_shadow_projection_xy);

    float blocker_depth;
    bool blocker_found = ShadowFindBlocker(sp, clip_pos, projection_scale, depth_gradient,
        dir, SHADOW_BLOCKER_SAMPLES, blocker_depth);
    float depth_delta = blocker_found ? saturate(sp.z - blocker_depth) : 0.0;
    float world_depth_gap = ShadowDepthGapToWorld(depth_delta);
    // Half the coverage-weighted world separation, in the tissue model's
    // transport units.
    sss_depth = 0.5 * world_depth_gap;
    if (!blocker_found && !plant_receiver) {
        return 1.0;
    }

    // Thin foliage can transmit from the back side and needs real visibility.
    if (ndotl < 1.0e-3 && !plant_receiver) {
        return 0.0;
    }

    // World-space penumbra: small-angle radius = gap * angular radius; XY
    // distortion must not change its size.
    float penumbra_radius_m = world_depth_gap * SHADOW_SUN_ANGULAR_RADIUS;
    // World-space cap keeps one maximum across positions/resolutions; the
    // footprint minimum wins if the controls overlap.
    float max_penumbra_radius_m = SHADOW_BLOCKER_SEARCH_RADIUS
        * (1.0 + SHADOW_PENUMBRA_CAP_BOOST);
    max_penumbra_radius_m = max(max_penumbra_radius_m, footprint_radius_m);
    penumbra_radius_m = clamp(penumbra_radius_m, footprint_radius_m, max_penumbra_radius_m);
    vec2 filter_offset_scale = penumbra_radius_m * projection_scale;

    // Sample budget from the local texel footprint; the physical disk is
    // unchanged and hardware bilinear PCF filters subtexel.
    vec2 filter_radius_texels = filter_offset_scale / ShadowFilterTexelScale(clip_pos);
    float penumbra_texels = max(filter_radius_texels.x, filter_radius_texels.y);
    // Ordered bounds: the sliders may be set either way round and clamp() is
    // undefined for minVal > maxVal.
    int step_count = clamp(int(SHADOW_PCF_MIN_SAMPLES + SHADOW_PCF_GAIN * penumbra_texels),
        min(SHADOW_PCF_MIN_SAMPLES, SHADOW_PCF_MAX_SAMPLES),
        max(SHADOW_PCF_MIN_SAMPLES, SHADOW_PCF_MAX_SAMPLES));
    if (plant_receiver) step_count = SHADOW_SSS_STEPS;

    // HW PCF may compare a texel center almost one texel away; the disk itself
    // is handled by the signed plane correction below, so no radius-sized bias.
    float receiver_depth = sp.z
        - ShadowReceiverBias(abs(clip_pos.xy) + filter_offset_scale, depth_gradient, 1.0);
    float shadow = 0.0;
    int early_samples = min(4, step_count);
    float inv_pcf = 1.0 / float(step_count);
    float radius_sq = 0.5 * inv_pcf;
    for (int i = 0; i < early_samples; ++i) {
        vec2 offset = filter_offset_scale * ShadowDiskOffset(dir, radius_sq, inv_pcf);
        vec2 uv = clamp(DistortShadowClip(clip_pos.xy + offset), vec2(0.0), vec2(1.0));
        shadow += textureLod(shadowtex1, vec3(uv, receiver_depth + dot(depth_gradient, offset)), 0.0);
    }
    // Plants complete their smaller budget so partial visibility is not
    // rounded to black/white.
    if (step_count > 4) {
        if (!plant_receiver && shadow < 0.5) {
            return 0.0;
        }
        if (!plant_receiver && shadow > 3.5) {
            return 1.0;
        }
        for (int i = 4; i < step_count; ++i) {
            vec2 offset = filter_offset_scale * ShadowDiskOffset(dir, radius_sq, inv_pcf);
            vec2 uv = saturate(DistortShadowClip(clip_pos.xy + offset));
            shadow += textureLod(shadowtex1, vec3(uv, receiver_depth + dot(depth_gradient, offset)), 0.0);
        }
    }
    shadow *= 1.0 / float(step_count);
    return shadow;
}

#if defined(SHADOW_PCSS)

struct PlantShadowEstimate {
    float visibility;
    // Negative depth marks a blocker after the receiver's initial segment.
    float sss_depth;
};

float PlantMapConfidence(vec3 shadow_clip, vec3 view_pos) {
    float extent = max(max(abs(shadow_clip.x), abs(shadow_clip.y)),
        length(view_pos) / min(shadowDistance, far));
    return 1.0 - smoothstep(SHADOW_SSS_FADE_START, 1.0, extent);
}

float PlantDistantPrior(float skylight) {
    // float sky = saturate(skylight);
    return skylight * skylight;
}

// Depth-only projected ray: one initial tissue segment, then external shelter.
// Occupancy tolerance 0..20 m view depth; exit distance scales by 0.2 (transport units).
PlantShadowEstimate TracePlantDistantShadow(vec3 receiver_view,
        vec3 light_view, vec2 jitter_uv, float stbn_dither, float maximum_reach_m) {
    PlantShadowEstimate result;
    result.visibility = 1.0;
    result.sss_depth = 0.0;
    vec4 origin_clip = ViewToClip(gbufferProjection, receiver_view);
    vec3 origin_ndc = origin_clip.xyz / origin_clip.w;
    vec4 light_clip = gbufferProjection * vec4(light_view, 0.0);
    vec3 direction = normalize(light_clip.xyz - origin_ndc * light_clip.w);
    vec3 origin_screen = origin_ndc * 0.5 + 0.5;
    vec3 boundary = step(vec3(0.0), direction);
    vec3 boundary_distance = abs(boundary - origin_screen)
        / max(abs(direction), vec3(1.0e-6));
    float ray_length = min(min(boundary_distance.x, boundary_distance.y), boundary_distance.z);
    vec4 end_clip = origin_clip + maximum_reach_m * light_clip;
    if (end_clip.w > 0.0) {
        vec3 end_screen = end_clip.xyz / end_clip.w * 0.5 + 0.5;
        ray_length = min(ray_length, length(end_screen - origin_screen));
    }
    float origin_offset = min(length(u_render_pixel_size), ray_length);
    vec3 ray_position = origin_screen + origin_offset * direction;
    // Twelve geometric intervals with ratio two: sum(2^i, i=0..11)=4095.
    vec3 ray_step = direction * ((ray_length - origin_offset) / 4095.0);
    bool initial_segment = true;
    for (int i = 0; i < 12; ++i) {
        vec3 sample_screen = ray_position + stbn_dither * ray_step;
        ray_position += ray_step;
        ray_step *= 2.0;
        vec2 sample_uv = sample_screen.xy + jitter_uv;
        if (any(lessThan(vec3(sample_uv, sample_screen.z), vec3(0.0)))
                || any(greaterThanEqual(vec3(sample_uv, sample_screen.z), vec3(1.0)))) break;
        float screen_depth = texelFetch(depthtex2, ivec2(sample_uv * u_render_res), 0).r;
        float gap_m = LinearDepthFromScreenDepth(sample_screen.z)
            - LinearDepthFromScreenDepth(screen_depth);
        bool inside = gap_m > 0.0 && gap_m < 20.0;
        if (inside) result.visibility = 0.0;
        if (initial_segment) {
            if (!inside) {
                vec3 exit_view = NDCToView(sample_screen * 2.0 - 1.0);
                result.sss_depth = 0.2 * distance(receiver_view, exit_view);
                initial_segment = false;
            }
        } else if (inside) {
            result.sss_depth = -1.0;
            break;
        }
    }
    return result;
}

#else

// At most twelve point depth reads per ray, no material/normal data;
// misses do not prove light.
struct PlantShadowEstimate {
    float blocking_confidence;
};

float PlantPixelWorld(float view_depth) {
    return 2.0 * view_depth / u_pixel_world_scale;
}

float PlantDepthQuantum(float view_depth) {
    return 2.0 * abs(gbufferProjectionInverse[2][3]) * view_depth * view_depth
        * 0.000000059604644775390625;
}

float PlantBorderPixels(vec2 scene_uv) {
    vec2 border = min(scene_uv, vec2(1.0) - scene_uv) * u_render_res;
    return min(border.x, border.y);
}

void PlantClipEnd(float origin_plane, float direction_plane, inout float ray_end_m) {
    if (direction_plane < 0.0) ray_end_m = min(ray_end_m, origin_plane / -direction_plane);
}

float PlantMapConfidence(vec3 shadow_clip, vec3 view_pos) {
    float clip_edge = max(abs(shadow_clip.x), abs(shadow_clip.y));
    float xy = 1.0 - smoothstep(SHADOW_SSS_FADE_START, 1.0, clip_edge);
    float z = 1.0 - smoothstep(SHADOW_SSS_FADE_START, 1.0, abs(shadow_clip.z));
    float radius = 1.0 - smoothstep(SHADOW_SSS_FADE_START, 1.0,
        length(view_pos) / min(shadowDistance, far));
    return xy * z * radius;
}

float PlantDistantPrior(float skylight) {
    float sky = saturate(skylight);
    return sky * sky;
}

PlantShadowEstimate TracePlantDistantShadow(vec3 receiver_view,
        vec3 receiver_normal_view, vec3 light_view, vec2 jitter_uv,
        float stbn_dither, float maximum_reach_m) {
    PlantShadowEstimate result;
    result.blocking_confidence = 0.0;
    float receiver_pixel_m = PlantPixelWorld(-receiver_view.z);
    float origin_bias_m = clamp(0.25 * receiver_pixel_m, 0.002, 0.05);
    vec3 p0 = receiver_view + origin_bias_m * light_view;
    vec4 clip0 = gbufferProjection * vec4(p0, 1.0);
    vec4 clip_direction = gbufferProjection * vec4(light_view, 0.0);
    if (clip0.w <= 0.0 || any(greaterThan(abs(clip0.xyz), vec3(clip0.w)))) return result;
    float ray_end_m = maximum_reach_m - origin_bias_m;
    PlantClipEnd(clip0.w + clip0.x, clip_direction.w + clip_direction.x, ray_end_m);
    PlantClipEnd(clip0.w - clip0.x, clip_direction.w - clip_direction.x, ray_end_m);
    PlantClipEnd(clip0.w + clip0.y, clip_direction.w + clip_direction.y, ray_end_m);
    PlantClipEnd(clip0.w - clip0.y, clip_direction.w - clip_direction.y, ray_end_m);
    PlantClipEnd(clip0.w + clip0.z, clip_direction.w + clip_direction.z, ray_end_m);
    PlantClipEnd(clip0.w - clip0.z, clip_direction.w - clip_direction.z, ray_end_m);
    if (ray_end_m <= 0.0) return result;
    vec4 clip1 = clip0 + ray_end_m * clip_direction;
    vec2 uv0 = clip0.xy / clip0.w * 0.5 + 0.5;
    vec2 uv1 = clip1.xy / clip1.w * 0.5 + 0.5;
    vec2 span_pixels = abs(uv1 - uv0) * u_render_res;
    float major_pixels = max(span_pixels.x, span_pixels.y);
    if (major_pixels < 2.0) return result;
    int steps = min(12, int(ceil(major_pixels)));
    float inverse_steps = 1.0 / float(steps);
    float k0 = 1.0 / clip0.w;
    float k1 = 1.0 / clip1.w;
    float self_radius_m = clamp(2.0 * receiver_pixel_m, 0.02, 0.25);
    float plane_epsilon_m = clamp(0.25 * receiver_pixel_m, 0.002, 0.03);
    float span_confidence = smoothstep(2.0, 8.0, major_pixels);
    ivec2 previous_texel = ivec2(-1);
    for (int i = 0; i < 12; ++i) {
        if (i >= steps) break;
        float fraction = (float(i) + stbn_dither) * inverse_steps;
        vec2 sample_uv = mix(uv0, uv1, fraction);
        ivec2 texel = ivec2(floor((sample_uv + jitter_uv) * u_render_res));
        if (any(lessThan(texel, ivec2(0))) || any(greaterThanEqual(texel, ivec2(u_render_res)))) continue;
        if (all(equal(texel, previous_texel))) {
            continue;
        }
        previous_texel = texel;
        // Iris copies opaque depth before hand/deferred: this layer excludes
        // hand geometry without ID reads.
        float screen_depth = texelFetch(depthtex2, texel, 0).r;
        if (screen_depth >= 1.0) continue;
        float surface_depth_m = LinearDepthFromScreenDepth(screen_depth);
        // Reciprocal W gives exact point depth (clip W is -view Z).
        float ray_depth_m = 1.0 / mix(k0, k1, fraction);
        float gap_m = ray_depth_m - surface_depth_m;
        float quantum_m = PlantDepthQuantum(surface_depth_m);
        float slab_m = clamp(max(2.0 * PlantPixelWorld(surface_depth_m),
            2.0 * quantum_m), 0.02, 0.25);
        if (gap_m <= origin_bias_m || gap_m >= slab_m) continue;
        // Only near hits need receiver-plane rejection; the normal comes from
        // direct lighting, no texture read.
        if (abs(surface_depth_m + receiver_view.z) <= self_radius_m) {
            vec2 texel_uv = (vec2(texel) + 0.5) / u_render_res - jitter_uv;
            vec3 surface_view = NDCToView(vec3(texel_uv * 2.0 - 1.0, screen_depth * 2.0 - 1.0));
            vec3 separation = surface_view - receiver_view;
            if (dot(separation, separation) <= self_radius_m * self_radius_m
                    && abs(dot(separation, receiver_normal_view)) <= plane_epsilon_m) {
                continue;
            }
        }
        result.blocking_confidence = span_confidence
            * smoothstep(0.0, 4.0, PlantBorderPixels(sample_uv))
            * (1.0 - smoothstep(0.5 * slab_m, slab_m, gap_m))
            * (1.0 - smoothstep(0.0625, 0.25, quantum_m));
        break;
    }
    return result;
}

#endif

#if defined(SHADOW_PCSS)

// Backlit sheen tuning: strength scales the highlight; white mix is 0 for pure
// white and 1 for the albedo-tinted endpoint.
const float PLANT_BACKLIGHT_SHEEN_STRENGTH = 0.45;
const float PLANT_SHEEN_WHITE_MIX = 0.95;

vec3 EvaluateOpaqueDirectLight(ivec2 tx, vec3 albedo, PBRMaterial material,
        int material_id, float vertex_ao, float sky_light,
        vec3 normal_world, vec3 geo_normal, vec3 view_pos, vec3 world_pos,
        vec3 view_to_eye, float ndotv, out vec3 caustic_brdf,
        out vec3 diffuse_reflectance) {
    caustic_brdf = vec3(0.0);
    diffuse_reflectance = vec3(0.0);
    float sunlight_gate = SunlightLeakGate(sky_light);
    if (sunlight_gate <= 0.0) {
        return albedo * material.emission * OPAQUE_PBR_EMISSION_SCALE;
    }
    float ndotl = saturate(dot(normal_world, WorldLightDir()));
    float amount = 0.0;
#if defined(DIM_OVERWORLD_OR_END)
    amount = PlantTransmissionPrior(material_id);
#endif
    bool plant_receiver = amount > 0.0;
    float plant_skylight = sky_light;
#if defined(WORLD_END)
    plant_skylight = 1.0;
#endif
    bool scatter_active = false;
#ifdef SHADOW_SSS
    scatter_active = plant_receiver && material.diffuse_weight > 0.0
        && SHADOW_SSS_TRANSMISSION > 0.0 && plant_skylight >= 0.1;
#endif
    bool shadow_needed = ndotl > 1.0e-3 || scatter_active;
    float plant_prior = PlantDistantPrior(plant_skylight);
    float map_confidence = 0.0;
    float map_visibility = 1.0;
    float map_depth = 0.0;
    float shadow_visibility = 0.0;
    float stbn_dither = 0.0;
    if (shadow_needed) {
#ifdef TAA
        stbn_dither = SampleSTBN(tx, STBNFrame());
#else
        stbn_dither = SampleSTBN(tx, 0);
#endif
        vec3 shadow_proj;
        vec3 shadow_clip;
        ProjectToShadowPair(world_pos, shadow_proj, shadow_clip);
        if (plant_receiver) {
            map_confidence = abs(shadow_clip.z) < 1.0
                ? PlantMapConfidence(shadow_clip, view_pos) : 0.0;
        } else {
            float clip_edge = max(abs(shadow_clip.x), abs(shadow_clip.y));
            float xy_coverage = 1.0 - smoothstep(SHADOW_SSS_FADE_START, 1.0, clip_edge);
            float z_coverage = 1.0 - smoothstep(SHADOW_SSS_FADE_START, 1.0, abs(shadow_clip.z));
            map_confidence = xy_coverage * z_coverage;
        }
        if (map_confidence > 0.0) {
            vec2 gradient = ShadowReceiverGradient(geo_normal);
            map_visibility = ShadowFilterPCSS(shadow_proj, shadow_clip, gradient,
                stbn_dither, plant_receiver, ndotl,
                plant_receiver ? PlantShadowFootprint(material_id) : 0.0, map_depth);
        }
        shadow_visibility = mix(plant_receiver ? plant_prior : 1.0, map_visibility, map_confidence);
    }

    float screen_visibility = 1.0;
    float screen_depth = 0.0;
    bool screen_eligible = false;
#if defined(SHADOW_SSS_SCREEN) && defined(DIM_OVERWORLD_OR_END)
    screen_eligible = plant_receiver && shadow_needed && plant_prior > 0.0 && map_confidence < 1.0;
    if (screen_eligible) {
        vec2 jitter_uv = vec2(0.0);
#ifdef TAA
        jitter_uv = u_taa_offset * 0.5;
#endif
        PlantShadowEstimate estimate = TracePlantDistantShadow(view_pos,
            ViewLightDir(), jitter_uv, stbn_dither, SHADOW_SSS_SCREEN_DISTANCE);
        screen_visibility = estimate.visibility;
        screen_depth = estimate.sss_depth;
        shadow_visibility = mix(plant_prior * screen_visibility, map_visibility, map_confidence);
    }
#endif

#if defined(CONTACT_SHADOW) && defined(DIM_OVERWORLD_OR_END)
    if (!plant_receiver && shadow_needed && shadow_visibility > 0.0) {
        vec3 geo_view_normal = normalize(mat3(gbufferModelView) * geo_normal);
        float contact_shadow = ContactShadowOcclusion(view_pos, geo_view_normal,
            dot(geo_normal, WorldLightDir()), stbn_dither);
        shadow_visibility = min(shadow_visibility, contact_shadow);
    }
#endif

    diffuse_reflectance = EvaluateDiffuseReflectance(albedo, material.f0, material.diffuse_weight);
    vec3 reflected = vec3(0.0);
    if (shadow_visibility > 0.0 && ndotl > 0.0) {
        vec3 half_vector = view_to_eye + WorldLightDir();
        vec3 half_dir = half_vector * inversesqrt(max(dot(half_vector, half_vector), 1e-8));
        float ndoth = saturate(dot(normal_world, half_dir));
        float vdoth = saturate(dot(view_to_eye, half_dir));
        vec3 diffuse_brdf;
        vec3 direct_brdf = EvaluateDirectBRDF(albedo, material.f0, material.diffuse_weight,
            material.perceptual_roughness, ndotv, ndotl, ndoth, vdoth, vdoth, diffuse_brdf);
        reflected = direct_brdf * ndotl * shadow_visibility;
    }
    vec3 scatter = vec3(0.0);
    vec3 sigma_a = vec3(0.0);
    vec3 sigma_s = vec3(0.0);
    float phase = 0.0;
    if (scatter_active) {
        PlantScatteringCoefficients(albedo, amount, sigma_a, sigma_s);
        float light_view = dot(WorldLightDir(), view_to_eye);
        phase = PHASE_ISOTROPIC;
        vec3 sigma_t = sigma_a + sigma_s;
        vec3 attenuation;
        if (map_confidence >= 1.0) {
            attenuation = exp(-sigma_t * map_depth);
        } else if (map_confidence <= 0.0) {
            attenuation = screen_depth < 0.0 ? vec3(0.0) : exp(-sigma_t * screen_depth);
        } else {
            vec3 far_attenuation = screen_depth < 0.0 ? vec3(0.0) : exp(-sigma_t * screen_depth);
            attenuation = mix(far_attenuation, exp(-sigma_t * map_depth), map_confidence);
        }
        // Art-directed constants. Only the sheen uses shadow visibility; tissue
        // SSS keeps its depth attenuation independent of PCSS visibility.
        vec3 tissue_scatter = 2.0 * sigma_s * phase * attenuation;
        float sun_alignment = saturate(-light_view);
        float backlight_sheen = PLANT_BACKLIGHT_SHEEN_STRENGTH * amount
            * Pow4(sun_alignment * sun_alignment) * shadow_visibility;
        vec3 sheen_tint = mix(vec3(1.0),
            albedo / max(max(albedo.r, albedo.g), albedo.b), PLANT_SHEEN_WHITE_MIX);
        scatter = SHADOW_SSS_TRANSMISSION * material.diffuse_weight
            * (tissue_scatter + backlight_sheen * sheen_tint);
    }
    reflected *= sunlight_gate;
    scatter *= sunlight_gate;
#if defined(CLOUD_SHADOW_ACTIVE)
    float cloud_shadow = CloudShadowTransmittance(world_pos);
    caustic_brdf = reflected * cloud_shadow;
    vec3 color = (reflected + scatter) * ground_light.rgb * cloud_shadow;
#else
    caustic_brdf = reflected;
    vec3 color = (reflected + scatter) * ground_light.rgb;
#endif
    return color + albedo * material.emission * OPAQUE_PBR_EMISSION_SCALE;
}

#else

vec3 EvaluateOpaqueDirectLight(ivec2 tx, vec3 albedo, PBRMaterial material,
        int material_id, float vertex_ao, float sky_light,
        vec3 normal_world, vec3 geo_normal, vec3 view_pos, vec3 world_pos,
        vec3 view_to_eye, float ndotv, out vec3 caustic_brdf,
        out vec3 diffuse_reflectance) {
    caustic_brdf = vec3(0.0);
    diffuse_reflectance = vec3(0.0);
    float sunlight_gate = SunlightLeakGate(sky_light);
    if (sunlight_gate <= 0.0) {
        return albedo * material.emission * OPAQUE_PBR_EMISSION_SCALE;
    }
    float ndotl = saturate(dot(normal_world, WorldLightDir()));
#if defined(SHADOW_SSS) && defined(DIM_OVERWORLD_OR_END)
    float transmission_prior = PlantTransmissionPrior(material_id);
#else
    float transmission_prior = 0.0;
#endif
    // Classification uses the base prior so SHADOW_SSS=0 keeps the angular
    // material; metal tissue still needs GGX shadows.
    bool plant_receiver = transmission_prior > 0.0;
    vec2 plant_angular = vec2(0.0);
    if (plant_receiver) {
        plant_angular = PlantAngularWeights(normal_world, WorldLightDir(),
            view_to_eye, PlantUsesTiltedSheets(material_id));
    }
    bool shadow_needed = plant_receiver
        ? (material.diffuse_weight > 0.0 && plant_angular.x + plant_angular.y > 1.0e-4)
            || (ndotl > 1.0e-3 && ndotv > 1.0e-5 && any(greaterThan(material.f0, vec3(0.0))))
        : ndotl > 1.0e-3;

    float plant_skylight = sky_light;
#if defined(WORLD_END)
    plant_skylight = 1.0;
#endif
    float plant_prior = PlantDistantPrior(plant_skylight);
    float map_confidence = 0.0;
    float map_visibility = 1.0;
    float shadow_occlusion = 0.0;
    float stbn_dither = 0.0;
    if (shadow_needed) {
#ifdef TAA
        stbn_dither = SampleSTBN(tx, STBNFrame());
#else
        stbn_dither = SampleSTBN(tx, 0);
#endif
        vec3 shadow_proj;
        vec3 shadow_clip;
        ProjectToShadowPair(world_pos, shadow_proj, shadow_clip);
        float clip_edge = max(abs(shadow_clip.x), abs(shadow_clip.y));
        float xy_coverage = 1.0 - smoothstep(SHADOW_SSS_FADE_START, 1.0, clip_edge);
        float z_coverage = 1.0 - smoothstep(SHADOW_SSS_FADE_START, 1.0, abs(shadow_clip.z));
        float shadow_coverage = xy_coverage * z_coverage;
        map_confidence = plant_receiver ? PlantMapConfidence(shadow_clip, view_pos) : shadow_coverage;
        if (map_confidence > 1.0e-3) {
            vec2 depth_gradient = ShadowReceiverGradient(geo_normal);
            map_visibility = ShadowFilterHardwarePCF(shadow_proj, shadow_clip, depth_gradient);
        }
        shadow_occlusion = mix(plant_receiver ? plant_prior : 1.0, map_visibility, map_confidence);
    }

    float screen_blocking = 0.0;
    bool screen_eligible = false;
#if defined(SHADOW_SSS_SCREEN) && defined(DIM_OVERWORLD_OR_END)
    screen_eligible = plant_receiver && shadow_needed && plant_prior > 0.0 && map_confidence < 1.0;
    if (screen_eligible) {
        vec2 jitter_uv = vec2(0.0);
#ifdef TAA
        jitter_uv = u_taa_offset * 0.5;
#endif
        vec3 geo_view = normalize(mat3(gbufferModelView) * geo_normal);
        PlantShadowEstimate estimate = TracePlantDistantShadow(view_pos, geo_view,
            ViewLightDir(), jitter_uv, stbn_dither, SHADOW_SSS_SCREEN_DISTANCE);
        screen_blocking = estimate.blocking_confidence;
        // Blend map and screen estimates once instead of multiplying two
        // shelter factors; a screen miss never releases the skylight prior.
        shadow_occlusion = mix(plant_prior * (1.0 - screen_blocking), map_visibility, map_confidence);
    }
#endif

#if defined(CONTACT_SHADOW) && defined(DIM_OVERWORLD_OR_END)
    if (!plant_receiver && shadow_needed && shadow_occlusion > 0.0) {
        vec3 geo_view_normal = normalize(mat3(gbufferModelView) * geo_normal);
        float contact_shadow = ContactShadowOcclusion(view_pos, geo_view_normal,
            dot(geo_normal, WorldLightDir()), stbn_dither);
        shadow_occlusion = min(shadow_occlusion, contact_shadow);
    }
#endif

    diffuse_reflectance = EvaluateDiffuseReflectance(albedo, material.f0, material.diffuse_weight);
    vec3 reflected = vec3(0.0);
    vec3 transmitted = vec3(0.0);
    if (shadow_occlusion > 0.0) {
        if (plant_receiver && material.diffuse_weight > 0.0) {
            vec3 budget = PlantInterfaceBudget(material.f0, material.diffuse_weight,
                dot(normal_world, view_to_eye)) * shadow_occlusion;
            reflected = budget * albedo * plant_angular.x;
            transmitted = budget * PlantTransmission(albedo, transmission_prior) * plant_angular.y;
        }
        if (ndotl > 0.0) {
            vec3 half_vector = view_to_eye + WorldLightDir();
            vec3 half_dir = half_vector * inversesqrt(max(dot(half_vector, half_vector), 1e-8));
            float ndoth = saturate(dot(normal_world, half_dir));
            float vdoth = saturate(dot(view_to_eye, half_dir));
            vec3 direct_brdf;
            if (plant_receiver) {
                direct_brdf = EvaluateDirectSpecularBRDF(material.f0, material.perceptual_roughness,
                    ndotv, ndotl, ndoth, vdoth);
            } else {
                vec3 diffuse_brdf;
                direct_brdf = EvaluateDirectBRDF(albedo, material.f0, material.diffuse_weight,
                    material.perceptual_roughness, ndotv, ndotl, ndoth, vdoth, vdoth, diffuse_brdf);
            }
            reflected += direct_brdf * ndotl * shadow_occlusion;
        }
    }
    reflected *= sunlight_gate;
    transmitted *= sunlight_gate;
    // Underwater caustics consume reflected light only, including GGX.
#if defined(CLOUD_SHADOW_ACTIVE)
    float cloud_shadow = CloudShadowTransmittance(world_pos);
    caustic_brdf = reflected * cloud_shadow;
    vec3 color = (reflected + transmitted) * ground_light.rgb * cloud_shadow;
#else
    caustic_brdf = reflected;
    vec3 color = (reflected + transmitted) * ground_light.rgb;
#endif
    return color + albedo * material.emission * OPAQUE_PBR_EMISSION_SCALE;
}

#endif

#endif // LIB_LIGHTING_OPAQUE_DIRECT_GLSL
