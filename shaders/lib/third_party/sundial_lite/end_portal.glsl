#ifndef LIB_THIRD_PARTY_SUNDIAL_LITE_END_PORTAL_GLSL
#define LIB_THIRD_PARTY_SUNDIAL_LITE_END_PORTAL_GLSL

// Copyright (C) 2026 GeForceLegend. GPL-3.0; see LICENSE.
// Adapted from https://github.com/GeForceLegend/Sundial-Lite

#include "/lib/contract/uniforms.glsl"

const vec3 END_PORTAL_COLORS[15] = vec3[](
    vec3(0.022087, 0.098399, 0.110818),
    vec3(0.011892, 0.095924, 0.089485),
    vec3(0.027636, 0.101689, 0.100326),
    vec3(0.046564, 0.109883, 0.114838),
    vec3(0.064901, 0.117696, 0.097189),
    vec3(0.063761, 0.086895, 0.123646),
    vec3(0.084817, 0.111994, 0.166380),
    vec3(0.097489, 0.154120, 0.091064),
    vec3(0.106152, 0.131144, 0.195191),
    vec3(0.097721, 0.110188, 0.187229),
    vec3(0.133516, 0.138278, 0.148582),
    vec3(0.070006, 0.243332, 0.235792),
    vec3(0.196766, 0.142899, 0.214696),
    vec3(0.047281, 0.315338, 0.321970),
    vec3(0.204675, 0.390010, 0.302066)
);

vec2 EndPortalLayer(vec2 coord, float layer) {
    vec2 offset = vec2(8.5 / layer,
        (1.0 + layer / 3.0) * (frameTimeCounter * 0.0015)) + 0.25;
    float angle = radians(layer * layer * 8642.0 + layer * 18.0);
    mat2 rotation = mat2(cos(angle), sin(angle), -sin(angle), cos(angle));
    return (4.5 - layer / 4.0) * (rotation * coord) + offset;
}

vec3 RenderEndPortal(vec3 view_direction) {
    vec3 world_direction = mat3(gbufferModelViewInverse) * view_direction;
    vec3 direction_abs = abs(world_direction);
    vec3 face_abs = step(vec3(max(direction_abs.x,
        max(direction_abs.y, direction_abs.z))), direction_abs);
    vec3 face = face_abs * sign(world_direction);
    float intersection = 1.0 / dot(face_abs, direction_abs);
    vec3 offset = face - world_direction * intersection;
    vec2 face_offset = vec2(
        offset.x * (face_abs.y + face.z) - offset.z * face.x,
        offset.y * (1.0 - face_abs.y) + offset.z * face_abs.y);
    vec2 coord = 0.5 + face_offset * 0.5;

    vec3 color = vec3(0.0);
    for (int i = 0; i < 15; ++i) {
        color += texture(gtexture, EndPortalLayer(coord, float(i + 1))).rgb
            * END_PORTAL_COLORS[i];
    }
    return clamp(color, vec3(0.0), vec3(1.0));
}

#endif // LIB_THIRD_PARTY_SUNDIAL_LITE_END_PORTAL_GLSL
