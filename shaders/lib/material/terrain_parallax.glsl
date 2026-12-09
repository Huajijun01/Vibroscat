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

mat2x3 ComputeTerrainParallaxUvGradientsWorld(vec3 surface_world_dx, vec3 surface_world_dy,
        vec2 surface_uv_dx, vec2 surface_uv_dy, vec3 normal_world) {
    // Invert the screen UV Jacobian to get the world tangents along increasing U and V, then
    // invert the surface basis so each gradient gives the world change that raises that UV.
    float uv_determinant = surface_uv_dx.x * surface_uv_dy.y - surface_uv_dy.x * surface_uv_dx.y;
    vec3 u_tangent_world = (surface_world_dx * surface_uv_dy.y - surface_world_dy * surface_uv_dx.y) / uv_determinant;
    vec3 v_tangent_world = (surface_world_dy * surface_uv_dx.x - surface_world_dx * surface_uv_dy.x) / uv_determinant;
    vec3 u_gradient_world = cross(v_tangent_world, normal_world)
        / dot(u_tangent_world, cross(v_tangent_world, normal_world));
    vec3 v_gradient_world = cross(normal_world, u_tangent_world)
        / dot(v_tangent_world, cross(normal_world, u_tangent_world));
    return mat2x3(u_gradient_world, v_gradient_world);
}

#if TERRAIN_PARALLAX_MODE == 1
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
        vec3 surface_ray_world,
        vec3 u_gradient_world,
        vec3 v_gradient_world,
        vec3 normal_world
#if defined(TERRAIN_PARALLAX_GENERATED_NORMALS_ACTIVE)
        , out bool has_generated_normal, out vec3 generated_normal_world
#endif // defined(TERRAIN_PARALLAX_GENERATED_NORMALS_ACTIVE)
        ) {
    vec2 inverse_range = 1.0 / atlas_range.zw;
    vec2 half_texel = 0.499 / atlas_size * inverse_range;
    vec2 tile_uv = (base_uv - atlas_range.xy) * inverse_range;
    vec2 weight;
    vec4 start_height = SampleTerrainParallaxHeights(tile_uv, atlas_range, atlas_size, half_texel, weight);
#if defined(TERRAIN_PARALLAX_GENERATED_NORMALS_ACTIVE)
    has_generated_normal = false;
#endif // defined(TERRAIN_PARALLAX_GENERATED_NORMALS_ACTIVE)
    if (dot(start_height, vec4(0.25)) >= 1.0) return base_uv;

    vec3 surface_ray = surface_ray_world * mat3(u_gradient_world, v_gradient_world, normal_world);
    vec3 ray_step = surface_ray / (float(TERRAIN_PARALLAX_STEPS) * abs(surface_ray.z));
    ray_step.xy *= TERRAIN_PARALLAX_SMOOTH_DEPTH * 0.2 * inverse_range;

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
#if defined(TERRAIN_PARALLAX_SMOOTH_HEIGHT_NORMALS_ACTIVE)
#ifdef TERRAIN_PARALLAX_INTERPOLATION
    has_generated_normal = mix(front_ray.z, ray.z, hit_fraction) < 1.0;
#else
    has_generated_normal = ray.z < 1.0;
#endif // TERRAIN_PARALLAX_INTERPOLATION
    if (has_generated_normal) {
        vec4 height = SampleTerrainParallaxHeights(hit_uv, atlas_range, atlas_size, half_texel, weight);
        vec2 negative_slope = vec2(
            mix(height.x - height.y, height.z - height.w, weight.y),
            mix(height.x - height.z, height.y - height.w, weight.x)
        );
        vec2 texel_slope = negative_slope * atlas_size;
        generated_normal_world = normalize(texel_slope.x * u_gradient_world + texel_slope.y * v_gradient_world
            + (5.0 / TERRAIN_PARALLAX_SMOOTH_DEPTH) * normal_world);
    }
#endif // defined(TERRAIN_PARALLAX_SMOOTH_HEIGHT_NORMALS_ACTIVE)
    return WrapTerrainParallaxUv(hit_uv, atlas_range);
}
#elif defined(TERRAIN_PARALLAX_VOXEL_ACTIVE)
float FetchTerrainParallaxVoxelDepth(ivec2 atlas_texel) {
    float height = texelFetch(normals, atlas_texel, 0).a;
    return height == 0.0 ? 0.0 : 1.0 - height;
}

vec2 ResolveTerrainVoxelParallaxUv(
        vec2 base_uv,
        vec4 atlas_range,
        vec2 atlas_size,
        vec3 surface_ray_world,
        vec3 u_gradient_world,
        vec3 v_gradient_world,
        vec3 normal_world
#if defined(TERRAIN_PARALLAX_GENERATED_NORMALS_ACTIVE)
        , out bool has_generated_normal, out vec3 generated_normal_world
#endif // defined(TERRAIN_PARALLAX_GENERATED_NORMALS_ACTIVE)
        ) {
#if defined(TERRAIN_PARALLAX_GENERATED_NORMALS_ACTIVE)
    has_generated_normal = false;
#endif // defined(TERRAIN_PARALLAX_GENERATED_NORMALS_ACTIVE)
    ivec2 atlas_origin = ivec2(round(atlas_range.xy * atlas_size));
    ivec2 tile_size = ivec2(round(atlas_range.zw * atlas_size));
    vec2 tile_texel = base_uv * atlas_size - vec2(atlas_origin);
    vec2 initial_cell = floor(tile_texel);
    ivec2 cell = ivec2(initial_cell) - tile_size * ivec2(floor(initial_cell / vec2(tile_size)));
    float cell_depth = FetchTerrainParallaxVoxelDepth(atlas_origin + cell);
    if (cell_depth == 0.0) return base_uv;

    vec2 ray_texels = (surface_ray_world * mat2x3(u_gradient_world, v_gradient_world)) * atlas_size * (0.2 * TERRAIN_PARALLAX_VOXEL_DEPTH);
    float ray_inward = -dot(surface_ray_world, normal_world);
    ivec2 direction = ivec2(sign(ray_texels));
    vec2 cell_fraction = tile_texel - initial_cell;
    vec2 depth_per_cell = vec2(0.0);
    // A stationary axis has no boundary event within the unit relief slab.
    vec2 boundary_depth = vec2(2.0);
    for (int axis = 0; axis < 2; ++axis) {
        if (direction[axis] != 0) {
            float distance_to_edge = direction[axis] > 0 ? 1.0 - cell_fraction[axis] : cell_fraction[axis];
            depth_per_cell[axis] = ray_inward / abs(ray_texels[axis]);
            boundary_depth[axis] = depth_per_cell[axis] * distance_to_edge;
        }
    }

    float hit_depth = -1.0;
#if defined(TERRAIN_PARALLAX_VOXEL_FACE_NORMALS_ACTIVE)
    ivec2 side_mask = ivec2(0);
#endif // defined(TERRAIN_PARALLAX_VOXEL_FACE_NORMALS_ACTIVE)
    for (int i = 0; i < TERRAIN_PARALLAX_VOXEL_STEPS; ++i) {
        float next_depth = min(boundary_depth.x, boundary_depth.y);
        if (next_depth > cell_depth) {
            hit_depth = cell_depth;
            break;
        }

        ivec2 crossed_axes = ivec2(equal(boundary_depth, vec2(next_depth)));
        ivec2 cell_step = crossed_axes * direction;
        boundary_depth += vec2(crossed_axes) * depth_per_cell;
        cell = (cell + cell_step + tile_size) % tile_size;
        cell_depth = FetchTerrainParallaxVoxelDepth(atlas_origin + cell);
        if (next_depth > cell_depth) {
            hit_depth = next_depth;
#if defined(TERRAIN_PARALLAX_VOXEL_FACE_NORMALS_ACTIVE)
            side_mask = -cell_step;
#endif // defined(TERRAIN_PARALLAX_VOXEL_FACE_NORMALS_ACTIVE)
            break;
        }
    }
    if (hit_depth < 0.0) return base_uv;

#if defined(TERRAIN_PARALLAX_VOXEL_FACE_NORMALS_ACTIVE)
    bool side_hit = any(notEqual(side_mask, ivec2(0)));
#if defined(TERRAIN_PARALLAX_VOXEL_TOP_FACE_NORMALS_ACTIVE)
    has_generated_normal = hit_depth > 0.0;
#else
    has_generated_normal = hit_depth > 0.0 && side_hit;
#endif // defined(TERRAIN_PARALLAX_VOXEL_TOP_FACE_NORMALS_ACTIVE)
    if (has_generated_normal) {
        generated_normal_world = normal_world;
        if (side_hit) {
            vec3 side_normal = vec3(0.0);
            if (side_mask.x != 0) side_normal += float(side_mask.x) * normalize(u_gradient_world);
            if (side_mask.y != 0) side_normal += float(side_mask.y) * normalize(v_gradient_world);
            generated_normal_world = all(notEqual(side_mask, ivec2(0))) ? normalize(side_normal) : side_normal;
        }
    }
#endif // defined(TERRAIN_PARALLAX_VOXEL_FACE_NORMALS_ACTIVE)
    return (vec2(atlas_origin + cell) + 0.5) / atlas_size;
}
#endif // TERRAIN_PARALLAX_MODE == 1

#endif // LIB_MATERIAL_TERRAIN_PARALLAX_GLSL
