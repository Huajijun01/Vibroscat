#ifndef LIB_SHADOW_END_LIGHT_BASIS_GLSL
#define LIB_SHADOW_END_LIGHT_BASIS_GLSL

// Fixed End light basis; row 2 of END_SHADOW_ROT is the toward-light direction.
const vec3 END_LIGHT_DIR = normalize(vec3(0.25, 0.41, -0.88));
const vec3 END_SHADOW_RIGHT = normalize(cross(vec3(0.0, 1.0, 0.0), END_LIGHT_DIR));
const vec3 END_SHADOW_UP = cross(END_LIGHT_DIR, END_SHADOW_RIGHT);
// mat3(a, b, c) takes columns, so the rows END_SHADOW_RIGHT / END_SHADOW_UP /
// END_LIGHT_DIR are assembled through their components.
const mat3 END_SHADOW_ROT = mat3(
    vec3(END_SHADOW_RIGHT.x, END_SHADOW_UP.x, END_LIGHT_DIR.x),
    vec3(END_SHADOW_RIGHT.y, END_SHADOW_UP.y, END_LIGHT_DIR.y),
    vec3(END_SHADOW_RIGHT.z, END_SHADOW_UP.z, END_LIGHT_DIR.z));

#endif // LIB_SHADOW_END_LIGHT_BASIS_GLSL
