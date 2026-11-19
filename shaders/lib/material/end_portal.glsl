#ifndef LIB_MATERIAL_END_PORTAL_GLSL
#define LIB_MATERIAL_END_PORTAL_GLSL

#include "/lib/contract/uniforms.glsl"

// Palette and per-layer constants follow the vanilla end portal core shader.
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

// UV-space layer transform; the drift term (3.0 + layer) * frameTimeCounter * 0.0005 equals
// vanilla (2.0 + layer / 1.5) * (GameTime * 1.5) / 2 under GameTime * 1.5 = frameTimeCounter * 0.0015.
vec2 EndPortalLayerCoord(vec2 face_coord, float layer) {
    float drift = (3.0 + layer) * frameTimeCounter * 0.0005;
    vec2 offset = vec2(17.0 / (layer * 2.0), drift) + 0.25;
    float angle = radians((layer * layer * 4321.0 + layer * 9.0) * 2.0);
    mat2 rotation = mat2(cos(angle), sin(angle), -sin(angle), cos(angle));
    return (4.5 - layer / 4.0) * (rotation * face_coord) + offset;
}

vec3 RenderEndPortal(vec3 view_direction) {
    vec3 world_direction = mat3(gbufferModelViewInverse) * view_direction;
    vec3 cube = world_direction / max(abs(world_direction.x),
        max(abs(world_direction.y), abs(world_direction.z)));
    vec2 face_offset;
    if (abs(world_direction.x) >= max(abs(world_direction.y), abs(world_direction.z))) {
        face_offset = vec2(cube.z * sign(world_direction.x), -cube.y);
    } else if (abs(world_direction.y) >= abs(world_direction.z)) {
        face_offset = vec2(-cube.x, -cube.z);
    } else {
        face_offset = vec2(-cube.x * sign(world_direction.z), -cube.y);
    }
    vec2 face_coord = 0.5 + face_offset * 0.5;

    vec3 color = vec3(0.0);
    for (int i = 0; i < 15; ++i) {
        color += texture(gtexture, EndPortalLayerCoord(face_coord, float(i + 1))).rgb
            * END_PORTAL_COLORS[i];
    }
    return clamp(color, vec3(0.0), vec3(1.0));
}

#endif // LIB_MATERIAL_END_PORTAL_GLSL
