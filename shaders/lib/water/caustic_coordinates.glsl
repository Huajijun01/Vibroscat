#ifndef LIB_WATER_CAUSTIC_COORDINATES_GLSL
#define LIB_WATER_CAUSTIC_COORDINATES_GLSL

// The receiver and shaft fields share the carrier and projection plane.
const mat2 SURFACE_CAUSTIC_ABSOLUTE_TO_UV = mat2(0.25, 0.0, 0.0, 0.25);
const mat2 GODRAY_CAUSTIC_ABSOLUTE_TO_UV = mat2(0.125, 0.0, 0.0, 0.125);
const vec2 CAUSTIC_ADVECTION_MPS = vec2(0.86140636021, 0.23905094417);
const float CAUSTIC_PLANE_Y = 64.0;

#endif // LIB_WATER_CAUSTIC_COORDINATES_GLSL
