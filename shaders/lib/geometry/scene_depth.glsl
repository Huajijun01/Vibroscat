#ifndef LIB_GEOMETRY_SCENE_DEPTH_GLSL
#define LIB_GEOMETRY_SCENE_DEPTH_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/geometry/coordinates.glsl"

// Opaque shading follows native GBuffer ownership with the selected distant
// source as fallback. Post-translucent readers also test the surviving
// translucent layer. Hand classification stays native.

float FetchSceneDepth(ivec2 texel, out float native_depth, out bool is_distant, out bool is_sky) {
    native_depth = texelFetch(depthtex0, texel, 0).r;
    is_distant = false;
    is_sky = false;
    if (native_depth < 1.0) {
        return native_depth;
    }
#if defined(DISTANT_HORIZONS)
    float dh_depth = texelFetch(dhDepthTex0, texel, 0).r;
    if (dh_depth < 1.0) {
        is_distant = true;
        return dh_depth;
    }
#endif // defined(DISTANT_HORIZONS)
#if defined(VOXY_ACTIVE)
    float voxy_depth = texelFetch(vxDepthTexOpaque, texel, 0).r;
    if (voxy_depth < 1.0) {
        is_distant = true;
        return voxy_depth;
    }
#endif // defined(VOXY_ACTIVE)
    is_sky = true;
    return 1.0;
}

float FetchSceneDepthUV(vec2 uv, out float native_depth, out bool is_distant, out bool is_sky) {
    native_depth = textureLod(depthtex0, uv, 0.0).r;
    is_distant = false;
    is_sky = false;
    if (native_depth < 1.0) {
        return native_depth;
    }
#if defined(DISTANT_HORIZONS)
    float dh_depth = textureLod(dhDepthTex0, uv, 0.0).r;
    if (dh_depth < 1.0) {
        is_distant = true;
        return dh_depth;
    }
#endif // defined(DISTANT_HORIZONS)
#if defined(VOXY_ACTIVE)
    ivec2 voxy_texel = clamp(
        ivec2(floor(uv * vec2(textureSize(depthtex0, 0)))),
        ivec2(0),
        ivec2(textureSize(vxDepthTexOpaque, 0)) - 1);
    float voxy_depth = texelFetch(vxDepthTexOpaque, voxy_texel, 0).r;
    if (voxy_depth < 1.0) {
        is_distant = true;
        return voxy_depth;
    }
#endif // defined(VOXY_ACTIVE)
    is_sky = true;
    return 1.0;
}

float FetchSolidSceneDepth(ivec2 texel, out bool is_distant, out bool is_sky) {
    float native_depth = texelFetch(depthtex1, texel, 0).r;
    is_distant = false;
    is_sky = false;
    if (native_depth < 1.0) {
        return native_depth;
    }
#if defined(DISTANT_HORIZONS)
    float dh_depth = texelFetch(dhDepthTex1, texel, 0).r;
    if (dh_depth < 1.0) {
        is_distant = true;
        return dh_depth;
    }
#endif // defined(DISTANT_HORIZONS)
#if defined(VOXY_ACTIVE)
    float voxy_depth = texelFetch(vxDepthTexOpaque, texel, 0).r;
    if (voxy_depth < 1.0) {
        is_distant = true;
        return voxy_depth;
    }
#endif // defined(VOXY_ACTIVE)
    is_sky = true;
    return 1.0;
}

float FetchSolidSceneDepthUV(vec2 uv, out bool is_distant, out bool is_sky) {
    float native_depth = textureLod(depthtex1, uv, 0.0).r;
    is_distant = false;
    is_sky = false;
    if (native_depth < 1.0) {
        return native_depth;
    }
#if defined(DISTANT_HORIZONS)
    float dh_depth = textureLod(dhDepthTex1, uv, 0.0).r;
    if (dh_depth < 1.0) {
        is_distant = true;
        return dh_depth;
    }
#endif // defined(DISTANT_HORIZONS)
#if defined(VOXY_ACTIVE)
    ivec2 voxy_texel = clamp(
        ivec2(floor(uv * vec2(textureSize(depthtex1, 0)))),
        ivec2(0),
        ivec2(textureSize(vxDepthTexOpaque, 0)) - 1);
    float voxy_depth = texelFetch(vxDepthTexOpaque, voxy_texel, 0).r;
    if (voxy_depth < 1.0) {
        is_distant = true;
        return voxy_depth;
    }
#endif // defined(VOXY_ACTIVE)
    is_sky = true;
    return 1.0;
}

float FetchFocusSceneDepth(ivec2 texel, out bool is_distant, out bool is_sky) {
    float native_depth = texelFetch(depthtex2, texel, 0).r;
    is_distant = false;
    is_sky = false;
    if (native_depth < 1.0) {
        return native_depth;
    }
#if defined(DISTANT_HORIZONS)
    float dh_depth = texelFetch(dhDepthTex1, texel, 0).r;
    if (dh_depth < 1.0) {
        is_distant = true;
        return dh_depth;
    }
#endif // defined(DISTANT_HORIZONS)
#if defined(VOXY_ACTIVE)
    float voxy_depth = texelFetch(vxDepthTexOpaque, texel, 0).r;
    if (voxy_depth < 1.0) {
        is_distant = true;
        return voxy_depth;
    }
#endif // defined(VOXY_ACTIVE)
    is_sky = true;
    return 1.0;
}

#if defined(VOXY_ACTIVE)
mat4 VoxySceneProjection(mat4 base_projection) {
    float p = u_voxy_inverse_clip.x;
    float q = u_voxy_inverse_clip.y;
    mat4 projection = base_projection;
    projection[2][2] = -(p + q) / (p - q);
    projection[3][2] = -2.0 / (p - q);
    projection[2][3] = -1.0;
    projection[3][3] = 0.0;
    return projection;
}
#endif // defined(VOXY_ACTIVE)

mat4 SceneProjectionMatrix(bool is_distant) {
#if defined(DISTANT_HORIZONS)
    if (is_distant) {
        return dhProjection;
    }
#endif // defined(DISTANT_HORIZONS)
#if defined(VOXY_ACTIVE)
    if (is_distant) {
        return VoxySceneProjection(gbufferProjection);
    }
#endif // defined(VOXY_ACTIVE)
    return gbufferProjection;
}

mat4 SceneProjectionInverseMatrix(bool is_distant) {
#if defined(DISTANT_HORIZONS)
    if (is_distant) {
        return dhProjectionInverse;
    }
#endif // defined(DISTANT_HORIZONS)
#if defined(VOXY_ACTIVE)
    if (is_distant) {
        float p = u_voxy_inverse_clip.x;
        float q = u_voxy_inverse_clip.y;
        mat4 inverse_projection = gbufferProjectionInverse;
        inverse_projection[2][2] = 0.0;
        inverse_projection[3][2] = -1.0;
        inverse_projection[2][3] = (q - p) * 0.5;
        inverse_projection[3][3] = (p + q) * 0.5;
        return inverse_projection;
    }
#endif // defined(VOXY_ACTIVE)
    return gbufferProjectionInverse;
}

mat4 ScenePreviousProjectionMatrix(bool is_distant) {
#if defined(DISTANT_HORIZONS)
    if (is_distant) {
        return dhPreviousProjection;
    }
#endif // defined(DISTANT_HORIZONS)
#if defined(VOXY_ACTIVE)
    if (is_distant) {
        return VoxySceneProjection(gbufferPreviousProjection);
    }
#endif // defined(VOXY_ACTIVE)
    return gbufferPreviousProjection;
}

vec3 SceneNDCToViewSparse(vec2 ndc_xy, float ndc_z, bool is_distant) {
    mat4 inverse_projection = SceneProjectionInverseMatrix(is_distant);
    vec3 view_h = vec3(
        inverse_projection[0][0] * ndc_xy.x,
        inverse_projection[1][1] * ndc_xy.y,
        inverse_projection[2][2] * ndc_z + inverse_projection[3][2]);
    return view_h / (inverse_projection[2][3] * ndc_z + inverse_projection[3][3]);
}

vec3 SceneNDCToView(vec3 ndc, bool is_distant) {
    return SceneNDCToViewSparse(ndc.xy, ndc.z, is_distant);
}

vec3 SceneViewToNDC(vec3 view_pos, bool is_distant) {
    mat4 projection = SceneProjectionMatrix(is_distant);
    vec3 clip = vec3(
        projection[0][0] * view_pos.x,
        projection[1][1] * view_pos.y,
        projection[2][2] * view_pos.z + projection[3][2]);
    return clip / -view_pos.z;
}

vec4 SceneViewToClip(vec3 view_pos, bool is_distant) {
    mat4 projection = SceneProjectionMatrix(is_distant);
    return vec4(projection[0].x * view_pos.x, projection[1].y * view_pos.y, projection[2].z * view_pos.z + projection[3].z, -view_pos.z);
}

float SceneInverseViewDepth(float screen_depth, bool is_distant) {
    float ndc_z = screen_depth * 2.0 - 1.0;
    mat4 inverse_projection = SceneProjectionInverseMatrix(is_distant);
    return ndc_z * inverse_projection[2][3] + inverse_projection[3][3];
}

vec4 SceneInverseViewDepth(vec4 screen_depth, bool is_distant) {
    vec4 ndc_z = screen_depth * 2.0 - 1.0;
    mat4 inverse_projection = SceneProjectionInverseMatrix(is_distant);
    return ndc_z * inverse_projection[2][3] + inverse_projection[3][3];
}

float SceneLinearDepth(float screen_depth, bool is_distant) {
    return 1.0 / SceneInverseViewDepth(screen_depth, is_distant);
}

vec4 SceneLinearDepth(vec4 screen_depth, bool is_distant) {
    return 1.0 / SceneInverseViewDepth(screen_depth, is_distant);
}

#if defined(DISTANT_SCENE_ACTIVE)
// Only after translucent geometry: colortex1.a is zero under native water,
// even when another translucent fragment has replaced its material ID.
float FetchVisibleSceneDepth(ivec2 texel, out float native_depth, out bool is_distant, out bool is_sky) {
    float depth = FetchSceneDepth(texel, native_depth, is_distant, is_sky);
#if defined(DISTANT_HORIZONS)
    if (native_depth < 1.0 && texelFetch(colortex1, texel, 0).a > 0.0) {
        float dh_depth = texelFetch(dhDepthTex0, texel, 0).r;
        if (SceneInverseViewDepth(dh_depth, true) > SceneInverseViewDepth(native_depth, false)) {
            is_distant = true;
            return dh_depth;
        }
    }
#elif defined(VOXY_ACTIVE)
    if (texelFetch(colortex1, texel, 0).a > 0.0) {
        float voxy_depth = texelFetch(vxDepthTexTrans, texel, 0).r;
        if (voxy_depth < 1.0) {
            float candidate_inverse = SceneInverseViewDepth(depth, is_distant);
            float interface_inverse = SceneInverseViewDepth(voxy_depth, true);
            if (is_sky || (is_distant ? interface_inverse >= candidate_inverse : interface_inverse > candidate_inverse)) {
                is_distant = true;
                is_sky = false;
                return voxy_depth;
            }
        }
    }
#endif // defined(DISTANT_HORIZONS)
    return depth;
}
#endif // defined(DISTANT_SCENE_ACTIVE)

vec3 SceneDepthToWorldPos(vec2 uv, float screen_depth, bool is_distant) {
    vec3 view_pos = SceneNDCToView(vec3(uv * 2.0 - 1.0, screen_depth * 2.0 - 1.0), is_distant);
    return (gbufferModelViewInverse * vec4(view_pos, 1.0)).xyz;
}

vec3 SceneDepthToWorldPosView(vec2 uv, float screen_depth, bool is_distant, out vec3 view_pos) {
    view_pos = SceneNDCToView(vec3(uv * 2.0 - 1.0, screen_depth * 2.0 - 1.0), is_distant);
    return (gbufferModelViewInverse * vec4(view_pos, 1.0)).xyz;
}

vec3 SceneToPrevious(vec3 screen_position_with_depth, bool is_distant, bool apply_camera_delta) {
    vec3 view_pos = SceneNDCToViewSparse(
        screen_position_with_depth.xy * 2.0 - 1.0, screen_position_with_depth.z * 2.0 - 1.0, is_distant);
    vec4 pos = vec4((gbufferModelViewInverse * vec4(view_pos, 1.0)).xyz, 1.0);
    if (apply_camera_delta) {
        pos.xyz += u_camera_delta;
    }
    pos = gbufferPreviousModelView * pos;
    pos = ScenePreviousProjectionMatrix(is_distant) * pos;
    pos /= pos.w;
    return pos.xyz * 0.5 + 0.5;
}

vec3 ScenePreviousScreenToView(vec3 screen_position, bool is_distant) {
    vec3 ndc = screen_position * 2.0 - 1.0;
    mat4 previous_projection = ScenePreviousProjectionMatrix(is_distant);
    float view_depth = previous_projection[3].z / (ndc.z + previous_projection[2].z);
    return ViewFromNDCDepth(ndc.xy, view_depth, previous_projection);
}

#endif // LIB_GEOMETRY_SCENE_DEPTH_GLSL
