#ifndef LIB_MATERIAL_TERRAIN_PARALLAX_GLSL
#define LIB_MATERIAL_TERRAIN_PARALLAX_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"

mat2x3 ComputeTerrainParallaxUvGradientsWorld(
        vec3 surface_world_dx,
        vec3 surface_world_dy,
        vec2 surface_uv_dx,
        vec2 surface_uv_dy,
        vec3 normal_world) {
    // The dual basis maps world displacements to screen differentials on the surface.
    vec3 dual_x = cross(surface_world_dy, normal_world);
    vec3 dual_y = cross(normal_world, surface_world_dx);
    mat2x3 screen_gradients_world = mat2x3(dual_x, dual_y) / dot(surface_world_dx, dual_x);
    return screen_gradients_world * transpose(mat2(surface_uv_dx, surface_uv_dy));
}

#if TERRAIN_PARALLAX_MODE == 1 || TERRAIN_PARALLAX_MODE == 3
vec4 FetchTerrainParallaxHeights(vec2 cell, vec2 atlas_origin, vec2 tile_size) {
    vec4 corners = mod(cell.xyxy + vec4(0.0, 0.0, 1.0, 1.0), tile_size.xyxy);
    ivec4 texel = ivec4(atlas_origin.xyxy + corners);
    vec4 height = vec4(
        texelFetch(normals, texel.xy, 0).a,
        texelFetch(normals, texel.zy, 0).a,
        texelFetch(normals, texel.xw, 0).a,
        texelFetch(normals, texel.zw, 0).a
    );
#if TERRAIN_PARALLAX_MODE == 1
    return height + step(height, vec4(0.0));
#else
    return height;
#endif // TERRAIN_PARALLAX_MODE == 1
}

float InterpolateTerrainParallaxHeight(vec4 height, vec2 weight) {
    vec2 rows = mix(height.xz, height.yw, weight.x);
    return mix(rows.x, rows.y, weight.y);
}
#endif // TERRAIN_PARALLAX_MODE == 1 || TERRAIN_PARALLAX_MODE == 3

#if TERRAIN_PARALLAX_MODE == 1
void UpdateTerrainParallaxHeights(vec2 tile_texel, vec2 atlas_origin, vec2 tile_size, inout vec2 cell, inout vec4 height) {
    vec2 next_cell = floor(tile_texel);
    if (next_cell == cell) return;
    cell = next_cell;
    height = FetchTerrainParallaxHeights(cell, atlas_origin, tile_size);
}
#elif defined(TERRAIN_PARALLAX_VOXEL_ACTIVE)
float FetchTerrainParallaxVoxelDepth(ivec2 atlas_texel) {
    float height = texelFetch(normals, atlas_texel, 0).a;
    return height == 0.0 ? 0.0 : 1.0 - height;
}
#elif TERRAIN_PARALLAX_MODE == 3
float TerrainParallaxHitFraction(float a, float b, float c) {
    // The first contact has nonnegative derivative. The b > 0 form includes the linear case.
    if (c >= 0.0) return 0.0;
    float discriminant = b * b - 4.0 * a * c;
    if (discriminant < 0.0 || max(a, b) <= 0.0) return 2.0;
    float radical = sqrt(discriminant);
    return b > 0.0 ? -2.0 * c / (b + radical) : (radical - b) / (2.0 * a);
}
#endif // TERRAIN_PARALLAX_MODE == 1

vec2 ResolveTerrainParallaxUv(
        vec2 base_uv,
        vec4 atlas_range,
        vec2 atlas_size,
        vec3 surface_ray_world,
        mat2x3 uv_gradients_world,
#if defined(TERRAIN_PARALLAX_GENERATED_NORMALS_ACTIVE)
        out bool has_generated_normal,
        out vec3 generated_normal_world,
#endif // defined(TERRAIN_PARALLAX_GENERATED_NORMALS_ACTIVE)
        vec3 normal_world) {
#if defined(TERRAIN_PARALLAX_GENERATED_NORMALS_ACTIVE)
    has_generated_normal = false;
#endif // defined(TERRAIN_PARALLAX_GENERATED_NORMALS_ACTIVE)
    vec2 atlas_origin = round(atlas_range.xy * atlas_size);
    vec2 tile_size = round(atlas_range.zw * atlas_size);
    vec2 tile_texel = base_uv * atlas_size - atlas_origin;
    vec2 ray_uv = surface_ray_world * uv_gradients_world;
    float ray_inward = -dot(surface_ray_world, normal_world);

#if TERRAIN_PARALLAX_MODE == 1
    vec3 ray = vec3(tile_texel - 0.5, 1.0);
    vec2 cell = floor(ray.xy);
    vec4 height = FetchTerrainParallaxHeights(cell, atlas_origin, tile_size);
    if (all(equal(height, vec4(1.0)))) return base_uv;

    const float relief = 0.2 * TERRAIN_PARALLAX_SMOOTH_DEPTH;
    vec3 ray_step = vec3(ray_uv * atlas_size * relief, -ray_inward) / (float(TERRAIN_PARALLAX_STEPS) * abs(ray_inward));
    float ray_delta = InterpolateTerrainParallaxHeight(height, fract(ray.xy)) - ray.z;
    vec3 front_ray;
    float front_delta;

    // The quadratic ramp reaches the bottom of the height field on the last step.
    const float step_increment = 2.0 / (float(TERRAIN_PARALLAX_STEPS) + 1.0);
    float step_scale = step_increment;
    for (int i = 0; i < TERRAIN_PARALLAX_STEPS; ++i) {
        front_ray = ray;
        front_delta = ray_delta;
        ray += ray_step * step_scale;
        UpdateTerrainParallaxHeights(ray.xy, atlas_origin, tile_size, cell, height);
        ray_delta = InterpolateTerrainParallaxHeight(height, fract(ray.xy)) - ray.z;
        if (ray_delta > 0.0) break;
        step_scale += step_increment;
    }

#ifdef TERRAIN_PARALLAX_BISECT
    for (int i = 0; i < TERRAIN_PARALLAX_BISECT_STEPS; ++i) {
        vec3 mid_ray = 0.5 * (front_ray + ray);
        UpdateTerrainParallaxHeights(mid_ray.xy, atlas_origin, tile_size, cell, height);
        float mid_delta = InterpolateTerrainParallaxHeight(height, fract(mid_ray.xy)) - mid_ray.z;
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
    ray = mix(front_ray, ray, hit_fraction);
#endif // TERRAIN_PARALLAX_INTERPOLATION
#if defined(TERRAIN_PARALLAX_SMOOTH_HEIGHT_NORMALS_ACTIVE)
    has_generated_normal = ray.z < 1.0;
    if (has_generated_normal) {
        UpdateTerrainParallaxHeights(ray.xy, atlas_origin, tile_size, cell, height);
        vec2 weight = fract(ray.xy);
        vec2 slope = mix(height.xx - height.yz, height.zy - height.ww, weight.yx);
        generated_normal_world = normalize(normal_world + uv_gradients_world * (slope * atlas_size * relief));
    }
#endif // defined(TERRAIN_PARALLAX_SMOOTH_HEIGHT_NORMALS_ACTIVE)
    return atlas_range.xy + fract((ray.xy + 0.5) / tile_size) * atlas_range.zw;
#elif defined(TERRAIN_PARALLAX_VOXEL_ACTIVE)
    vec2 cell = mod(floor(tile_texel), tile_size);
    float cell_depth = FetchTerrainParallaxVoxelDepth(ivec2(atlas_origin + cell));
    if (cell_depth == 0.0) return base_uv;

    vec2 ray_texels = ray_uv * atlas_size * (0.2 * TERRAIN_PARALLAX_VOXEL_DEPTH);
    vec2 direction = sign(ray_texels);
    vec2 edge = step(0.0, ray_texels);
    vec2 wrap_edge = mix(vec2(-1.0), tile_size, edge);
    bvec2 stationary = equal(ray_texels, vec2(0.0));
    vec2 depth_per_cell = ray_inward / mix(abs(ray_texels), vec2(1.0), stationary);
    vec2 boundary = mix(abs(edge - fract(tile_texel)) * depth_per_cell, vec2(2.0), stationary);

    float hit_depth = -1.0;
#if defined(TERRAIN_PARALLAX_VOXEL_FACE_NORMALS_ACTIVE)
    vec2 side_mask = vec2(0.0);
#endif // defined(TERRAIN_PARALLAX_VOXEL_FACE_NORMALS_ACTIVE)
    for (int i = 0; i < TERRAIN_PARALLAX_VOXEL_STEPS; ++i) {
        float next_depth = min(boundary.x, boundary.y);
        if (next_depth > cell_depth) {
            hit_depth = cell_depth;
            break;
        }

        vec2 crossed = vec2(equal(boundary, vec2(next_depth)));
        vec2 cell_step = crossed * direction;
        boundary += crossed * depth_per_cell;
        cell += cell_step;
        cell -= vec2(equal(cell, wrap_edge)) * direction * tile_size;
        cell_depth = FetchTerrainParallaxVoxelDepth(ivec2(atlas_origin + cell));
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
    bool side_hit = any(notEqual(side_mask, vec2(0.0)));
#if defined(TERRAIN_PARALLAX_VOXEL_TOP_FACE_NORMALS_ACTIVE)
    has_generated_normal = hit_depth > 0.0;
#else
    has_generated_normal = hit_depth > 0.0 && side_hit;
#endif // defined(TERRAIN_PARALLAX_VOXEL_TOP_FACE_NORMALS_ACTIVE)
    generated_normal_world = normal_world;
    if (side_hit) {
        vec3 side_normal = side_mask.x * normalize(uv_gradients_world[0]) + side_mask.y * normalize(uv_gradients_world[1]);
        generated_normal_world = all(notEqual(side_mask, vec2(0.0))) ? normalize(side_normal) : side_normal;
    }
#endif // defined(TERRAIN_PARALLAX_VOXEL_FACE_NORMALS_ACTIVE)
    return (atlas_origin + cell + 0.5) / atlas_size;
#elif TERRAIN_PARALLAX_MODE == 3
    const float relief = 0.2 * TERRAIN_PARALLAX_ANALYTIC_DEPTH;
    vec2 origin = tile_texel - 0.5;
    vec2 ray_texels = ray_uv * atlas_size * (relief / abs(ray_inward));
    vec2 direction = sign(ray_texels);
    vec2 cell = mix(floor(origin), ceil(origin) - 1.0, lessThan(ray_texels, vec2(0.0)));
    vec2 weight = origin - cell;
    vec2 edge = step(0.0, ray_texels);
    bvec2 stationary = equal(ray_texels, vec2(0.0));
    vec2 depth_per_cell = 1.0 / mix(abs(ray_texels), vec2(1.0), stationary);
    vec2 boundary = mix(abs(edge - weight) * depth_per_cell, vec2(2.0), stationary);
    float entry = 0.0;

    for (int i = 0; i < TERRAIN_PARALLAX_ANALYTIC_STEPS; ++i) {
        vec4 depth = 1.0 - FetchTerrainParallaxHeights(cell, atlas_origin, tile_size);
        float exit_depth = min(1.0, min(boundary.x, boundary.y));
        float span = exit_depth - entry;
        vec2 delta = ray_texels * span;
        vec2 slope = depth.yz - depth.xx;
        float twist = (depth.w - depth.z) - slope.x;
        vec2 gradient = slope + twist * weight.yx;
        float a = -twist * delta.x * delta.y;
        float b = span - dot(gradient, delta);
        float c = entry - InterpolateTerrainParallaxHeight(depth, weight);
        float hit = TerrainParallaxHitFraction(a, b, c);
        if (hit <= 1.0 || exit_depth == 1.0) {
            vec2 hit_weight = weight + delta * min(hit, 1.0);
#if defined(TERRAIN_PARALLAX_GENERATED_NORMALS_ACTIVE)
            has_generated_normal = entry > 0.0 || hit > 0.0;
            vec2 hit_slope = slope + twist * hit_weight.yx;
            generated_normal_world = normalize(normal_world + uv_gradients_world * (hit_slope * atlas_size * relief));
#endif // defined(TERRAIN_PARALLAX_GENERATED_NORMALS_ACTIVE)
            return atlas_range.xy + fract((cell + hit_weight + 0.5) / tile_size) * atlas_range.zw;
        }

        bvec2 crossed = equal(boundary, vec2(exit_depth));
        weight = mix(weight + delta, 1.0 - edge, crossed);
        cell += vec2(crossed) * direction;
        boundary += vec2(crossed) * depth_per_cell;
        entry = exit_depth;
    }
    return base_uv;
#endif // TERRAIN_PARALLAX_MODE == 1
}

#endif // LIB_MATERIAL_TERRAIN_PARALLAX_GLSL
