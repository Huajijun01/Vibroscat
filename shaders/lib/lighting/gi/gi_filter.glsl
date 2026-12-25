#ifndef LIB_LIGHTING_GI_GI_FILTER_GLSL
#define LIB_LIGHTING_GI_GI_FILTER_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/core/noise.glsl"
#include "/lib/core/packing.glsl"
#include "/lib/color/color_conversion.glsl"
#include "/lib/geometry/coordinates.glsl"

const float GI_HISTORY_LIMIT = float(ACTIVE_GI_MODE == 2 ? RSM_HISTORY_FRAMES : SSGI_HISTORY_FRAMES);
const float GI_RESPONSE_FRAMES = 8.0;
const float GI_NORMAL_DOT_FLOOR = 0.95;

// Both history attachments have half-display allocations. TAAU crops their
// lower-left active rectangle; projection UVs still span the complete view.
ivec2 GIHistorySize() {
    return max(ivec2(floor(u_render_res * 0.5)), ivec2(1));
}

// offset_code selects one block endpoint per axis; two endpoints also cover
// odd-size blocks.
vec2 RepresentativePixel(ivec2 gi_texel, int offset_code, vec2 block_scale) {
    vec2 selector = vec2(offset_code & 1, (offset_code >> 1) & 1);
    return floor((vec2(gi_texel) + selector) * block_scale) - selector + 0.5;
}

vec2 RepresentativePixelUV(ivec2 gi_texel, int offset_code) {
    return RepresentativePixel(gi_texel, offset_code, u_render_res / vec2(GIHistorySize())) / u_render_res;
}

// Fits oct6 normal + 15 signed change states into finite half bit patterns so
// age stays independent of a noisy estimate.
float PackGIHistoryNormal(vec3 normal_world, float change_count) {
    uvec2 oct = uvec2(round(saturate(EncodeOctahedralNormal(normal_world)) * 63.0));
    uint count = uint(clamp(round(abs(change_count)), 0.0, GI_RESPONSE_FRAMES - 1.0));
    uint state = count + (change_count < 0.0 ? 7u : 0u);
    uint payload = oct.x + (oct.y << 6) + (state << 12);
    uint code = payload < 30720u ? payload + 0x0400u : payload - 30720u + 0x8400u;
    return unpackHalf2x16(code).x;
}

uint GIHistoryPayload(vec4 metadata) {
    uint code = packHalf2x16(vec2(metadata.r, 0.0)) & 65535u;
    return (code & 0x8000u) == 0u ? code - 0x0400u : code - 0x8400u + 30720u;
}

vec3 GIHistoryNormal(vec4 metadata) {
    uint payload = GIHistoryPayload(metadata);
    return DecodeOctahedralNormal(vec2(payload & 63u, (payload >> 6) & 63u) * (1.0 / 63.0));
}

// RGBA16F: oct6 normal/change count, second moment, view depth, and exact age
// code age[0:7]/representative[8:9]/source[10]. Age zero is invalid.
vec4 EncodeGIHistory(vec3 normal_world, float depth_view, float age, int offset_code, float second_moment, float change_count) {
    int code = int(clamp(age, 1.0, GI_HISTORY_LIMIT)) + 256 * offset_code + 1024 * int(ACTIVE_GI_MODE == 2);
    return vec4(PackGIHistoryNormal(normal_world, change_count), clamp(second_moment, 0.0, 65504.0), min(depth_view, 65000.0), float(code));
}

float GIHistoryAge(vec4 metadata) {
    if (any(isnan(metadata)) || any(isinf(metadata)) || metadata.b <= 0.0) return 0.0;
    int code = int(round(metadata.a));
    if ((code >> 10) != int(ACTIVE_GI_MODE == 2)) return 0.0;
    float age = float(code & 255);
    return age <= GI_HISTORY_LIMIT ? age : 0.0;
}

float GIHistoryChange(vec4 metadata) {
    uint state = GIHistoryPayload(metadata) >> 12;
    return state <= 7u ? float(state) : -float(state - 7u);
}

int GIHistoryOffset(vec4 metadata) {
    return (int(round(metadata.a)) >> 8) & 3;
}

vec3 ReceiverViewFromUV(vec2 sample_uv, float depth_view, bool previous) {
    vec2 ndc_xy = sample_uv * 2.0 - 1.0;
#ifdef TAA
    ndc_xy -= previous ? u_taa_offset_previous : u_taa_offset;
#endif // TAA
    mat4 projection = previous ? gbufferPreviousProjection : gbufferProjection;
    return ViewFromNDCDepth(ndc_xy, depth_view, projection);
}

// Barycentric at the origin: affine interpolation has zero spatial first
// moment, so repeated reprojection cannot advect a light ramp.
vec3 GIHistoryTriangleWeights(vec2 a, vec2 b, vec2 c) {
    vec3 result = vec3(-1.0);
    vec2 ab = b - a;
    vec2 ac = c - a;
    float area = ab.x * ac.y - ab.y * ac.x;
    if (!(abs(area) < 1.0e-5)) {
        result = vec3(b.x * c.y - b.y * c.x, c.x * a.y - c.y * a.x, a.x * b.y - a.y * b.x) / area;
    }
    return result;
}

// Depth error is measured along the ray to its receiver-plane intersection,
// not the legitimate displacement along a grazing plane; opposite sides are invalid.
bool GIHistoryMatchesPlane(vec3 sample_view, vec3 receiver_view, vec3 normal_view, float plane_tolerance_m, float depth_tolerance_m) {
    float receiver_plane = dot(receiver_view, normal_view);
    float sample_plane = dot(sample_view, normal_view);
    float plane_error_m = dot(sample_view - receiver_view, normal_view);
    return receiver_plane * sample_plane > 0.0
        && abs(plane_error_m) <= plane_tolerance_m
        && dot(sample_view, sample_view) * plane_error_m * plane_error_m
            <= depth_tolerance_m * depth_tolerance_m * sample_plane * sample_plane;
}

bool AccumulateGIHistoryTap(
        ivec2 sample_texel,
        vec2 sample_uv,
        vec2 delta,
        vec4 metadata,
        float weight,
        vec3 previous_view,
        vec3 normal_previous_view,
        vec3 normal_world,
        float plane_tolerance_m,
        float reject_radius_m,
        inout vec3 history_irradiance,
        inout float history_age,
        inout float history_weight,
        inout float history_change_count,
        inout float history_second_moment,
        inout float weight_sum) {
    if (weight <= 0.0) return false;
    vec3 sample_view = ReceiverViewFromUV(sample_uv, metadata.b, true);
    if (!GIHistoryMatchesPlane(sample_view, previous_view, normal_previous_view, plane_tolerance_m, reject_radius_m)) return false;
    float age = GIHistoryAge(metadata);
    if (age < 1.0 || dot(normal_world, GIHistoryNormal(metadata)) < GI_NORMAL_DOT_FLOOR) return false;
    vec3 irradiance = texelFetch(colortex9, sample_texel, 0).rgb;
    if (any(isnan(irradiance)) || any(isinf(irradiance))) return false;
    float pixel_distance2 = dot(delta, delta);
    if (pixel_distance2 < 1.0e-6) {
        history_irradiance = irradiance;
        history_age = age;
        history_weight = 1.0;
        history_change_count = GIHistoryChange(metadata);
        history_second_moment = metadata.g;
        return true;
    }
    history_irradiance += irradiance * weight;
    history_age += age * weight;
    history_change_count += GIHistoryChange(metadata) * weight;
    history_second_moment += metadata.g * weight;
    weight_sum += weight;
    return false;
}

// Disocclusion prior: nearby converged same-plane samples, capped at age 16,
// deliberately below the donor's true history age.
void BootstrapGIHistory(
        vec2 previous_uv,
        vec3 previous_view,
        vec3 normal_previous_view,
        vec3 normal_world,
        out vec3 history_irradiance,
        out float history_age,
        out float history_weight,
        out float history_change_count,
        out float history_second_moment) {
    history_irradiance = vec3(0.0);
    history_age = 0.0;
    history_weight = 0.0;
    history_change_count = 0.0;
    history_second_moment = 0.0;
    ivec2 history_size = GIHistorySize();
    ivec2 base_texel = ivec2(floor(previous_uv * vec2(history_size) - 0.5));
    float plane_tolerance_m = 0.015 + abs(previous_view.z) * 0.0015;
    float pixel_world_scale_prev = abs(gbufferPreviousProjection[1][1]) * u_render_res.y;
    float footprint_m = abs(previous_view.z) * 6.0 / pixel_world_scale_prev;
    float support_radius_m = saturate(0.10 + 4.0 * footprint_m);
    float weight_sum = 0.0;
    for (int i = 0; i < 24; ++i) {
        int radius = i < 8 ? 2 : (i < 16 ? 4 : 8);
        int direction = i & 7;
        ivec2 offset = direction < 4 ? ivec2(direction < 2 ? -radius : 1 + radius, direction & 1)
            : ivec2(direction & 1, direction < 6 ? -radius : 1 + radius);
        ivec2 sample_texel = base_texel + offset;
        if (any(lessThan(sample_texel, ivec2(0))) || any(greaterThanEqual(sample_texel, history_size))) continue;
        vec4 metadata = texelFetch(colortex10, sample_texel, 0);
        float age = GIHistoryAge(metadata);
        if (age < 32.0 || dot(normal_world, GIHistoryNormal(metadata)) < GI_NORMAL_DOT_FLOOR) continue;
        vec2 sample_uv = RepresentativePixelUV(sample_texel, GIHistoryOffset(metadata));
        vec3 sample_view = ReceiverViewFromUV(sample_uv, metadata.b, true);
        vec3 delta_view = sample_view - previous_view;
        float plane_distance = abs(dot(delta_view, normal_previous_view)) / plane_tolerance_m;
        if (!GIHistoryMatchesPlane(sample_view, previous_view, normal_previous_view,
                plane_tolerance_m, support_radius_m)
                || dot(delta_view, delta_view) > support_radius_m * support_radius_m) continue;
        vec3 irradiance = texelFetch(colortex9, sample_texel, 0).rgb;
        if (any(isnan(irradiance)) || any(isinf(irradiance))) continue;
        vec2 pixel_delta = (sample_uv - previous_uv) * u_render_res * 0.5;
        float confidence = saturate(age / 64.0);
        float weight = exp2(-0.04 * dot(pixel_delta, pixel_delta)) * (1.0 - plane_distance) * (1.0 - plane_distance) * confidence * confidence;
        history_irradiance += irradiance * weight;
        history_second_moment += metadata.g * weight;
        weight_sum += weight;
    }
    if (weight_sum <= 1.0e-5) return;
    history_irradiance /= weight_sum;
    history_second_moment /= weight_sum;
    history_age = 16.0;
    history_weight = 1.0;
}

// Camera-only reprojection cannot track arbitrary moving objects; every tap
// is validated before its irradiance is read.
void ReprojectGIHistory(
        vec3 receiver_world,
        vec3 normal_world,
        out vec3 history_irradiance,
        out float history_age,
        out float history_weight,
        out float history_change_count,
        out float history_second_moment) {
    history_irradiance = vec3(0.0);
    history_age = 0.0;
    history_weight = 0.0;
    history_change_count = 0.0;
    history_second_moment = 0.0;
    if (frameCounter < 2 || dot(u_camera_delta, u_camera_delta) > 64.0) return;
    // FOV changes (sprint/flight) do not invalidate world-space history;
    // rejecting a projection-scale change would reset the whole screen.
    vec3 previous_view;
    vec4 previous_clip = PreviousClipFromWorld(receiver_world, previous_view);
    if (previous_clip.w <= 0.0) return;
    vec2 previous_uv = previous_clip.xy / previous_clip.w * 0.5 + 0.5;
#ifdef TAA
    previous_uv += u_taa_offset_previous * 0.5;
#endif // TAA
    vec2 support_margin = 18.0 / u_render_res;
    if (any(lessThan(previous_uv, -support_margin)) || any(greaterThanEqual(previous_uv, vec2(1.0) + support_margin))) return;

    ivec2 history_size = GIHistorySize();
    // At odd resolutions rounded endpoints can land past the block boundary;
    // the half-pixel correction keeps them in the search fan.
    vec2 block_scale = u_render_res / vec2(history_size);
    ivec2 owner_texel = clamp(ivec2(ceil((previous_uv * u_render_res + 0.5) / block_scale)) - 1, ivec2(0), history_size - 1);
    vec4 owner_metadata = texelFetch(colortex10, owner_texel, 0);
    vec2 owner_delta = RepresentativePixelUV(owner_texel, GIHistoryOffset(owner_metadata)) - previous_uv;
    ivec2 primary_corner = ivec2(greaterThan(owner_delta, vec2(0.0)));
    // RGBA8 octahedral storage cannot represent 0.5 exactly; restoring block
    // axes within its quantization cell avoids large grazing-angle depth error.
    vec3 axis_normal = vec3(greaterThan(abs(normal_world), vec3(0.99998))) * sign(normal_world);
    vec3 plane_normal_world = dot(axis_normal, axis_normal) > 0.5 ? axis_normal : normal_world;
    vec3 normal_previous_view = normalize(mat3(gbufferPreviousModelView) * plane_normal_world);
    float plane_tolerance_m = 0.015 + abs(previous_view.z) * 0.0015;
    float pixel_world_scale_prev = abs(gbufferPreviousProjection[1][1]) * u_render_res.y;
    float footprint_m = abs(previous_view.z) * 6.0 / pixel_world_scale_prev;
    float reject_radius_m = 0.05 + footprint_m;
    // Stationary receiver (or exact endpoint match): skip the quad search.
    if (dot(owner_delta * u_render_res, owner_delta * u_render_res) < 1.0e-6) {
        float age = GIHistoryAge(owner_metadata);
        vec3 sample_view = ReceiverViewFromUV(previous_uv, owner_metadata.b, true);
        if (age >= 1.0 && dot(normal_world, GIHistoryNormal(owner_metadata)) >= GI_NORMAL_DOT_FLOOR
                && GIHistoryMatchesPlane(sample_view, previous_view, normal_previous_view,
                    plane_tolerance_m, reject_radius_m)) {
            vec3 irradiance = texelFetch(colortex9, owner_texel, 0).rgb;
            if (!any(isnan(irradiance)) && !any(isinf(irradiance))) {
                history_irradiance = irradiance;
                history_age = age;
                history_weight = 1.0;
                history_change_count = GIHistoryChange(owner_metadata);
                history_second_moment = owner_metadata.g;
                return;
            }
        }
    }
    float weight_sum = 0.0;
    // Representatives sit at block endpoints, not centers; the loop visits
    // quads toward the target from the owning representative (4 candidates).
    for (int candidate = 0; candidate < 4; ++candidate) {
        ivec2 corner = primary_corner ^ ivec2(candidate & 1, candidate >> 1);
        ivec2 base_texel = owner_texel - corner;
        if (any(lessThan(base_texel, ivec2(0))) || any(greaterThanEqual(base_texel + 1, history_size))) continue;
        ivec2 sample_texel_0 = base_texel;
        ivec2 sample_texel_1 = base_texel + ivec2(1, 0);
        ivec2 sample_texel_2 = base_texel + ivec2(0, 1);
        ivec2 sample_texel_3 = base_texel + ivec2(1, 1);
        vec4 metadata_0 = texelFetch(colortex10, sample_texel_0, 0);
        vec4 metadata_1 = texelFetch(colortex10, sample_texel_1, 0);
        vec4 metadata_2 = texelFetch(colortex10, sample_texel_2, 0);
        vec4 metadata_3 = texelFetch(colortex10, sample_texel_3, 0);
        vec2 sample_uv_0 = RepresentativePixelUV(sample_texel_0, GIHistoryOffset(metadata_0));
        vec2 sample_uv_1 = RepresentativePixelUV(sample_texel_1, GIHistoryOffset(metadata_1));
        vec2 sample_uv_2 = RepresentativePixelUV(sample_texel_2, GIHistoryOffset(metadata_2));
        vec2 sample_uv_3 = RepresentativePixelUV(sample_texel_3, GIHistoryOffset(metadata_3));
        vec2 delta_0 = (sample_uv_0 - previous_uv) * u_render_res;
        vec2 delta_1 = (sample_uv_1 - previous_uv) * u_render_res;
        vec2 delta_2 = (sample_uv_2 - previous_uv) * u_render_res;
        vec2 delta_3 = (sample_uv_3 - previous_uv) * u_render_res;
        vec3 triangle = GIHistoryTriangleWeights(delta_0, delta_1, delta_2);
        vec4 weights = vec4(triangle, 0.0);
        if (any(lessThan(triangle, vec3(-1.0e-5)))) {
            triangle = GIHistoryTriangleWeights(delta_3, delta_2, delta_1);
            weights = vec4(0.0, triangle.z, triangle.y, triangle.x);
        }
        if (any(lessThan(triangle, vec3(-1.0e-5)))) continue;
        weights = max(weights, vec4(0.0));
        if (AccumulateGIHistoryTap(sample_texel_0, sample_uv_0, delta_0, metadata_0, weights.x,
                previous_view, normal_previous_view, normal_world, plane_tolerance_m, reject_radius_m,
                history_irradiance, history_age, history_weight, history_change_count, history_second_moment, weight_sum)) return;
        if (AccumulateGIHistoryTap(sample_texel_1, sample_uv_1, delta_1, metadata_1, weights.y,
                previous_view, normal_previous_view, normal_world, plane_tolerance_m, reject_radius_m,
                history_irradiance, history_age, history_weight, history_change_count, history_second_moment, weight_sum)) return;
        if (AccumulateGIHistoryTap(sample_texel_2, sample_uv_2, delta_2, metadata_2, weights.z,
                previous_view, normal_previous_view, normal_world, plane_tolerance_m, reject_radius_m,
                history_irradiance, history_age, history_weight, history_change_count, history_second_moment, weight_sum)) return;
        if (AccumulateGIHistoryTap(sample_texel_3, sample_uv_3, delta_3, metadata_3, weights.w,
                previous_view, normal_previous_view, normal_world, plane_tolerance_m, reject_radius_m,
                history_irradiance, history_age, history_weight, history_change_count, history_second_moment, weight_sum)) return;
        break;
    }
    if (weight_sum < 0.05) {
        BootstrapGIHistory(
            previous_uv,
            previous_view,
            normal_previous_view,
            normal_world,
            history_irradiance,
            history_age,
            history_weight,
            history_change_count,
            history_second_moment);
        return;
    }
    history_irradiance /= weight_sum;
    history_age /= weight_sum;
    history_change_count /= weight_sum;
    history_second_moment /= weight_sum;
    history_weight = saturate(weight_sum);
}

// RGB16F attachment writes truncate and would bias the history accumulator
// downward; round to adjacent exact half values with unbiased probability.
vec3 QuantizeGIHistory(vec3 irradiance, ivec2 gi_texel, int frame) {
    irradiance = clamp(irradiance, vec3(0.0), vec3(65504.0));
    uint packed_rg = packHalf2x16(irradiance.rg);
    uint packed_b = packHalf2x16(vec2(irradiance.b, 0.0));
    uvec3 codes = uvec3(packed_rg & 65535u, packed_rg >> 16, packed_b & 65535u);
    vec3 nearest = vec3(unpackHalf2x16(packed_rg), unpackHalf2x16(packed_b).x);
    uvec3 lower_codes = codes - uvec3(greaterThan(nearest, irradiance));
    vec3 lower = vec3(unpackHalf2x16(lower_codes.r).x, unpackHalf2x16(lower_codes.g).x, unpackHalf2x16(lower_codes.b).x);
    uvec3 upper_codes = min(lower_codes + 1u, uvec3(31743u));
    vec3 upper = vec3(unpackHalf2x16(upper_codes.r).x, unpackHalf2x16(upper_codes.g).x, unpackHalf2x16(upper_codes.b).x);
    vec3 probability = (irradiance - lower) / max(upper - lower, vec3(5.960464477539063e-8));
    uint random_bits = LowBias32Hash(uint(gi_texel.x) ^ (uint(gi_texel.y) * 0x9e3779b9u) ^ (uint(frame) * 0x85ebca6bu));
    vec3 thresholds = vec3(random_bits & 1023u, (random_bits >> 10) & 1023u, random_bits >> 20)
        * vec3(1.0 / 1024.0, 1.0 / 1024.0, 1.0 / 4096.0);
    return mix(lower, upper, lessThan(thresholds, probability));
}

// Same RGBA16F conversion bias as irradiance; the offset hash decorrelates
// color and variance rounding.
float QuantizeGISecondMoment(float second_moment, ivec2 gi_texel, int frame) {
    return QuantizeGIHistory(vec3(second_moment), gi_texel + ivec2(13, 29), frame).r;
}

// Irradiance filters before albedo demodulation, per Schied et al., SVGF (2017).
// history_age carries the reprojected age in and the accepted post-update age out.
vec3 AccumulateGI(
        vec3 current_irradiance,
        float sample_sigma,
        vec3 history_irradiance,
        float history_weight,
        inout float history_age,
        inout float history_change_count,
        inout float history_second_moment) {
    float current_luminance = Luminance(current_irradiance);
    if (history_weight < 0.05) {
        history_age = 1.0;
        history_change_count = 0.0;
        history_second_moment = current_luminance * current_luminance;
        return current_irradiance;
    }
    float history_luminance = Luminance(history_irradiance);
    float temporal_sigma = sqrt(max(history_second_moment - history_luminance * history_luminance, 0.0));
    // noise_extent is angular/lighting contrast, not estimator noise: it must
    // not veto a changed light on an unchanged plane. Variance covers rare hits.
    float noise_extent = 1.25 * temporal_sigma + 0.015 + 0.05 * max(current_luminance, history_luminance);
    float change = abs(current_luminance - history_luminance) / max(noise_extent, 0.015);
    float age = min(floor(history_age) + 1.0, GI_HISTORY_LIMIT);
    float previous_change_count = history_change_count;
    history_change_count = 0.0;
    if (history_age >= 16.0 && change > 1.0) {
        float direction = sign(current_luminance - history_luminance);
        float count = sign(previous_change_count) == direction ? floor(abs(previous_change_count)) + 1.0 : 1.0;
        if (count >= GI_RESPONSE_FRAMES) {
            age = 2.0;
        } else {
            history_change_count = direction * count;
        }
    }
    history_age = age;
    // The cap bounds both the real age and the EMA window 1/age drives.
    history_second_moment = mix(history_second_moment, current_luminance * current_luminance, 1.0 / age);
    return mix(history_irradiance, current_irradiance, 1.0 / age);
}

// Rejects on current-frame representative geometry, never on history.
void SampleGITap(
        ivec2 sample_texel,
        ivec2 gi_size,
        vec2 block_scale,
        vec2 receiver_pixel,
        vec4 receiver_plane,
        float inverse_tolerance,
        vec3 normal_world,
        uint normal_code,
        vec2 phase,
        bool recovery,
        out vec3 irradiance,
        out float age,
        out float weight) {
    // Clamp the loads at screen edges, but give out-of-range taps no weight.
    ivec2 address = clamp(sample_texel, ivec2(0), gi_size - 1);
    vec4 metadata = texelFetch(colortex10, address, 0);
    vec3 radiance = texelFetch(colortex9, address, 0).rgb;
    // deferred4 writes exact integer age and representative fields.
    int code = int(metadata.a);
    float sample_age = float(code & 255);
    vec2 sample_pixel = RepresentativePixel(sample_texel, code >> 8, block_scale);
    float plane_distance = abs(dot(vec3(sample_pixel, 1.0), receiver_plane.xyz)
        * metadata.b - receiver_plane.w) * inverse_tolerance;
    float minimum_age = recovery ? 16.0 : 1.0;
    bool valid = all(equal(sample_texel, address)) && sample_age >= minimum_age && plane_distance < 1.0;
    uint payload = GIHistoryPayload(metadata);
    if (valid && (payload & 4095u) != normal_code) {
        vec3 sample_normal = DecodeOctahedralNormal(vec2(payload & 63u, (payload >> 6) & 63u) * (1.0 / 63.0));
        valid = dot(normal_world, sample_normal) >= GI_NORMAL_DOT_FLOOR;
    }
    vec2 spatial_delta = (sample_pixel - receiver_pixel) / block_scale;
    // A flat slope at zero attenuates fluctuations from half-precision depth.
    float plane_weight = 1.0 - plane_distance * plane_distance;
    float confidence = saturate(sample_age / 64.0);
    confidence *= confidence;
    irradiance = valid ? radiance : vec3(0.0);
    age = valid ? sample_age : 0.0;
    float spatial_weight = recovery ? exp2(-0.04 * dot(spatial_delta, spatial_delta))
        : max(0.0625, 1.0 + dot(spatial_delta, phase));
    weight = valid ? spatial_weight * plane_weight * plane_weight * confidence : 0.0;
}

bool ReconstructGI(ivec2 scene_texel, vec3 receiver_view, vec3 normal_world, out vec3 reconstructed) {
    // Symmetric filtering also smooths mature sampling error; output stays
    // outside the history so real light is not diffused back in.
    ivec2 gi_size = GIHistorySize();
    vec2 block_scale = u_render_res / vec2(gi_size);
    vec2 receiver_pixel = vec2(scene_texel) + 0.5;
    vec2 filter_position = receiver_pixel / block_scale - 0.5;
    ivec2 base_texel = ivec2(floor(filter_position));
    // Tilt the twelve-tap footprint toward the receiver within each quad.
    vec2 phase = (fract(filter_position) - 0.5) * 0.375;
    vec3 normal_view = normalize(mat3(gbufferModelView) * normal_world);
    vec2 plane_xy = normal_view.xy / vec2(gbufferProjection[0].x, gbufferProjection[1].y);
    vec2 ray_bias = gbufferProjection[2].xy - 1.0;
#ifdef TAA
    ray_bias -= u_taa_offset;
#endif // TAA
    vec4 receiver_plane = vec4(plane_xy * (2.0 / u_render_res), dot(plane_xy, ray_bias) - normal_view.z, dot(receiver_view, normal_view));
    float inverse_tolerance = 1.0 / (0.015 + abs(receiver_view.z) * 0.0015);
    uvec2 normal_oct = uvec2(round(saturate(EncodeOctahedralNormal(normal_world)) * 63.0));
    uint normal_code = normal_oct.x + (normal_oct.y << 6);
    vec3 irradiance_sum = vec3(0.0);
    float weight_sum = 0.0;
    float maximum_age = 0.0;
    for (int y = 0; y < 2; ++y) {
        for (int x = 0; x < 2; ++x) {
            vec3 irradiance;
            float age;
            float weight;
            SampleGITap(base_texel + ivec2(x, y), gi_size, block_scale,
                receiver_pixel, receiver_plane, inverse_tolerance,
                normal_world, normal_code, phase, false, irradiance, age, weight);
            irradiance_sum += irradiance * weight;
            weight_sum += weight;
            maximum_age = max(maximum_age, age);
        }
    }
    if (maximum_age > 0.0) {
        for (int i = 0; i < 8; ++i) {
            ivec2 offset;
            if (i < 4) offset = ivec2(i < 2 ? -1 : 2, i & 1);
            else offset = ivec2(i & 1, i < 6 ? -1 : 2);
            vec3 irradiance;
            float age;
            float weight;
            SampleGITap(base_texel + offset, gi_size, block_scale,
                receiver_pixel, receiver_plane, inverse_tolerance,
                normal_world, normal_code, phase, false, irradiance, age, weight);
            irradiance_sum += irradiance * weight;
            weight_sum += weight;
        }
        // Bounded extended support for young disocclusion footprints; ages come
        // from real history only.
        float support_strength = saturate(1.0 - maximum_age / 32.0);
        support_strength *= support_strength;
        for (int i = 0; i < 16 && maximum_age < 8.0; ++i) {
            int radius = i < 8 ? 4 : 8;
            int direction = i & 7;
            ivec2 offset = direction < 4 ? ivec2(direction < 2 ? -radius : 1 + radius, direction & 1)
                : ivec2(direction & 1, direction < 6 ? -radius : 1 + radius);
            vec3 irradiance;
            float age;
            float weight;
            SampleGITap(base_texel + offset, gi_size, block_scale,
                receiver_pixel, receiver_plane, inverse_tolerance,
                normal_world, normal_code, phase, true, irradiance, age, weight);
            weight *= support_strength;
            irradiance_sum += irradiance * weight;
            weight_sum += weight;
        }
    }
    // A half-res representative can miss a thin receiver; zero beats borrowed
    // neighbor irradiance.
    reconstructed = weight_sum > 1.0e-5 ? irradiance_sum / weight_sum : vec3(0.0);
    return weight_sum > 1.0e-5;
}

#endif // LIB_LIGHTING_GI_GI_FILTER_GLSL
