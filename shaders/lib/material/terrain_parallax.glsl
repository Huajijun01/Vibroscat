#ifndef LIB_MATERIAL_TERRAIN_PARALLAX_GLSL
#define LIB_MATERIAL_TERRAIN_PARALLAX_GLSL

// Terrain parallax adapted from Sundial-Lite, Copyright (C) 2026 GeForceLegend.
// GNU General Public License v3.0. https://github.com/GeForceLegend/Sundial-Lite

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"

vec2 WrapTerrainParallaxUv(vec2 tile_uv, vec4 atlas_range) {
    return atlas_range.xy + fract(tile_uv) * atlas_range.zw;
}

vec3 TerrainParallaxFilterFootprint(vec2 uv_dx, vec2 uv_dy, vec2 atlas_size) {
    vec2 dx = uv_dx * atlas_size;
    vec2 dy = uv_dy * atlas_size;
    vec3 covariance = vec3(dot(vec2(dx.x, dy.x), vec2(dx.x, dy.x)),
        dot(vec2(dx.x, dy.x), vec2(dx.y, dy.y)), dot(vec2(dx.y, dy.y), vec2(dx.y, dy.y)));
    float half_trace = 0.5 * (covariance.x + covariance.z);
    float radius = length(vec2(0.5 * (covariance.x - covariance.z), covariance.y));
    float major_variance = half_trace + radius;
    float minor_variance = half_trace - radius;
    vec2 major_axis = vec2(covariance.y, major_variance - covariance.x);
    if (dot(major_axis, major_axis) == 0.0) major_axis = vec2(1.0, 0.0);
    vec2 sample_step_uv = normalize(major_axis) * (sqrt(major_variance) * 0.25) / atlas_size;
    return vec3(sample_step_uv, 0.5 * log2(max(1.0, minor_variance)));
}

vec4 SampleTerrainParallaxAlbedo(vec2 uv, vec4 atlas_range, vec3 footprint, float center_alpha) {
    vec2 tile_uv = (uv - atlas_range.xy) / atlas_range.zw;
    vec2 step_uv = footprint.xy / atlas_range.zw;
    vec4 weighted_albedo = vec4(0.0);
    float max_alpha = 0.0;
    for (int i = 0; i < 4; ++i) {
        vec2 sample_uv = WrapTerrainParallaxUv(tile_uv + (float(i) - 0.5) * step_uv, atlas_range);
        vec4 texel = textureLod(gtexture, sample_uv, footprint.z);
        weighted_albedo += vec4(texel.rgb * texel.a, texel.a);
        max_alpha = max(max_alpha, texel.a);
    }
    weighted_albedo.rgb /= max(weighted_albedo.a, 1e-5);
    weighted_albedo.a = clamp(weighted_albedo.a * 0.25 + float(max_alpha > 0.999), 0.0, 1.0) * clamp(center_alpha * 10.0, 0.0, 1.0);
    return weighted_albedo;
}

vec4 SampleTerrainParallaxHeights(vec2 tile_uv, vec4 atlas_range, vec2 atlas_size, vec2 half_texel, out vec2 weight) {
    vec2 low_texel = WrapTerrainParallaxUv(tile_uv - half_texel, atlas_range) * atlas_size;
    ivec2 low = ivec2(low_texel);
    ivec2 high = ivec2(WrapTerrainParallaxUv(tile_uv + half_texel, atlas_range) * atlas_size);
    vec4 height = vec4(
        texelFetch(normals, low, 0).a,
        texelFetch(normals, ivec2(high.x, low.y), 0).a,
        texelFetch(normals, ivec2(low.x, high.y), 0).a,
        texelFetch(normals, high, 0).a
    );
    weight = fract(low_texel);
    return height + clamp(1.0 - height * 1e10, vec4(0.0), vec4(1.0));
}

float SampleTerrainParallaxHeight(vec2 tile_uv, vec4 atlas_range, vec2 atlas_size, vec2 half_texel) {
    vec2 weight;
    vec4 height = SampleTerrainParallaxHeights(tile_uv, atlas_range, atlas_size, half_texel, weight);
    return mix(mix(height.x, height.y, weight.x), mix(height.z, height.w, weight.x), weight.y);
}

vec2 ResolveTerrainParallaxUv(
        vec2 base_uv,
        vec4 atlas_range,
        vec2 atlas_size,
        vec3 view_pos,
        mat3 surface_planes,
        vec3 normal_view
#if defined(TERRAIN_PARALLAX_HEIGHT_NORMALS_ACTIVE)
        , out bool has_height_normal, out vec3 height_normal_view
#endif // defined(TERRAIN_PARALLAX_HEIGHT_NORMALS_ACTIVE)
        ) {
    vec2 inverse_range = 1.0 / atlas_range.zw;
    vec2 half_texel = 0.499 / atlas_size * inverse_range;
    vec2 tile_uv = (base_uv - atlas_range.xy) * inverse_range;
    vec2 weight;
    vec4 start_height = SampleTerrainParallaxHeights(tile_uv, atlas_range, atlas_size, half_texel, weight);
#if defined(TERRAIN_PARALLAX_HEIGHT_NORMALS_ACTIVE)
    has_height_normal = false;
#endif // defined(TERRAIN_PARALLAX_HEIGHT_NORMALS_ACTIVE)
    if (dot(start_height, vec4(0.25)) >= 1.0) return base_uv;

    // The atlas UV planes restricted to the surface give the UV change per block.
    vec3 u_plane = vec3(surface_planes[0].y, surface_planes[1].y, surface_planes[2].y);
    vec3 v_plane = vec3(surface_planes[0].z, surface_planes[1].z, surface_planes[2].z);
    vec3 u_gradient_view = u_plane - normal_view * dot(u_plane, normal_view);
    vec3 v_gradient_view = v_plane - normal_view * dot(v_plane, normal_view);
    vec3 view_ray = view_pos * mat3(u_gradient_view, v_gradient_view, normal_view);
    vec3 ray_step = view_ray / (float(TERRAIN_PARALLAX_STEPS) * abs(view_ray.z));
    ray_step.xy *= TERRAIN_PARALLAX_DEPTH * 0.2 * inverse_range;

    float step_increment = 2.0 / float(TERRAIN_PARALLAX_STEPS);
    float step_scale = step_increment;
    vec3 ray = vec3(tile_uv, 1.0);
    float ray_delta = mix(mix(start_height.x, start_height.y, weight.x),
        mix(start_height.z, start_height.w, weight.x), weight.y) - ray.z;
    vec3 front_ray = ray;
    float front_delta = ray_delta;
    for (int i = 0; i < TERRAIN_PARALLAX_STEPS; ++i) {
        front_ray = ray;
        front_delta = ray_delta;
        ray += ray_step * step_scale;
        ray_delta = SampleTerrainParallaxHeight(ray.xy, atlas_range, atlas_size, half_texel) - ray.z;
        if (ray_delta > 0.0) break;
        step_scale += step_increment;
    }

#ifdef TERRAIN_PARALLAX_BISECT
    for (int i = 0; i < TERRAIN_PARALLAX_BISECT_STEPS; ++i) {
        vec3 mid_ray = 0.5 * (front_ray + ray);
        float mid_delta = SampleTerrainParallaxHeight(mid_ray.xy, atlas_range, atlas_size, half_texel) - mid_ray.z;
        if (mid_delta > 0.0) {
            ray = mid_ray;
            ray_delta = mid_delta;
        } else {
            front_ray = mid_ray;
            front_delta = mid_delta;
        }
    }
#endif // TERRAIN_PARALLAX_BISECT
#ifdef TERRAIN_PARALLAX_INTERPOLATION
    float hit_fraction = -front_delta / (ray_delta - front_delta);
    vec2 hit_uv = mix(front_ray.xy, ray.xy, hit_fraction);
#else
    vec2 hit_uv = ray.xy;
#endif // TERRAIN_PARALLAX_INTERPOLATION
#if defined(TERRAIN_PARALLAX_HEIGHT_NORMALS_ACTIVE)
#ifdef TERRAIN_PARALLAX_INTERPOLATION
    has_height_normal = mix(front_ray.z, ray.z, hit_fraction) < 1.0;
#else
    has_height_normal = ray.z < 1.0;
#endif // TERRAIN_PARALLAX_INTERPOLATION
    if (has_height_normal) {
        vec4 height = SampleTerrainParallaxHeights(hit_uv, atlas_range, atlas_size, half_texel, weight);
        vec2 negative_slope = vec2(
            mix(height.x - height.y, height.z - height.w, weight.y),
            mix(height.x - height.z, height.y - height.w, weight.x)
        );
        vec2 texel_slope = negative_slope * atlas_size;
        height_normal_view = normalize(texel_slope.x * u_gradient_view + texel_slope.y * v_gradient_view
            + (5.0 / TERRAIN_PARALLAX_DEPTH) * normal_view);
    }
#endif // defined(TERRAIN_PARALLAX_HEIGHT_NORMALS_ACTIVE)
    return WrapTerrainParallaxUv(hit_uv, atlas_range);
}

#endif // LIB_MATERIAL_TERRAIN_PARALLAX_GLSL
