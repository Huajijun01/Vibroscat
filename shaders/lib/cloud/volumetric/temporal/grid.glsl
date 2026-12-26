#ifndef LIB_CLOUD_VOLUMETRIC_TEMPORAL_GRID_GLSL
#define LIB_CLOUD_VOLUMETRIC_TEMPORAL_GRID_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/noise.glsl"

#if CLOUD_RECONSTRUCTION_MODE == 1 && CLOUD_TEMPORAL_UPSCALING > 1

const int CLOUD_CHECKERBOARD_AREA = CLOUD_TEMPORAL_UPSCALING * CLOUD_TEMPORAL_UPSCALING;

ivec2 CloudCheckerboardOffset() {
    return ivec2(u_cloud_checkerboard_offset);
}

ivec2 CloudCheckerboardSize(ivec2 image_size) {
    ivec2 cells = (ivec2(u_render_res) + ivec2(CLOUD_TEMPORAL_UPSCALING - 1)) / CLOUD_TEMPORAL_UPSCALING;
    return min(cells, image_size);
}

ivec2 CloudCheckerboardSamplePosition(ivec2 cell) {
    return cell * CLOUD_TEMPORAL_UPSCALING + CloudCheckerboardOffset();
}

ivec2 CloudCheckerboardCell(ivec2 full_res_texel) {
    return full_res_texel / CLOUD_TEMPORAL_UPSCALING;
}

#endif // CLOUD_RECONSTRUCTION_MODE == 1 && CLOUD_TEMPORAL_UPSCALING > 1

// TAAU traces only the lower-left scene rectangle of the display-relative image.
ivec2 CloudCurrentImageSize() {
    return max(ivec2(u_render_res * CLOUD_CURRENT_SCALE), ivec2(1));
}

vec2 CloudCurrentSamplePosition(ivec2 cell) {
    vec2 low_size = vec2(CloudCurrentImageSize());
    vec2 cell_size = u_render_res / low_size;
#if CLOUD_TEMPORAL_UPSCALING == 1
    vec2 r2_offset = vec2(0.5);
#else
    vec2 r2_offset = R2Offset();
#endif // CLOUD_TEMPORAL_UPSCALING == 1
    return (vec2(cell) + r2_offset) * cell_size;
}

// Low-res texel centers sit at (id + r2_offset) * cell_size in full-res pixels, so lattice coordinates are valid centers.
vec2 CloudCurrentGridPosition(ivec2 full_res_texel) {
    vec2 low_size = vec2(CloudCurrentImageSize());
    vec2 cell_size = u_render_res / low_size;
#if CLOUD_TEMPORAL_UPSCALING == 1
    vec2 r2_offset = vec2(0.5);
#else
    vec2 r2_offset = R2Offset();
#endif // CLOUD_TEMPORAL_UPSCALING == 1
    return (vec2(full_res_texel) + 0.5) / cell_size - r2_offset;
}

#endif // LIB_CLOUD_VOLUMETRIC_TEMPORAL_GRID_GLSL
