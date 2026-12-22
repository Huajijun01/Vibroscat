#ifndef LIB_GEOMETRY_SCENE_DEPTH_GLSL
#define LIB_GEOMETRY_SCENE_DEPTH_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/geometry/coordinates.glsl"

// Native geometry owns the GBuffer. Only empty texels fall back to the distant renderer.
float ResolveSceneDepth(ivec2 texel, float native_depth, bool solid, out bool is_distant, out bool is_sky) {
    float depth = native_depth;
#if defined(DISTANT_HORIZONS)
    if (native_depth >= 1.0) {
        depth = solid ? texelFetch(dhDepthTex1, texel, 0).r : texelFetch(dhDepthTex0, texel, 0).r;
    }
#elif defined(VOXY_ACTIVE)
    if (native_depth >= 1.0) depth = texelFetch(vxDepthTexOpaque, texel, 0).r;
#endif // defined(DISTANT_HORIZONS)
    is_sky = depth >= 1.0;
    is_distant = native_depth >= 1.0 && !is_sky;
    return depth;
}

float FetchSceneDepth(ivec2 texel, out float native_depth, out bool is_distant, out bool is_sky) {
    native_depth = texelFetch(depthtex0, texel, 0).r;
    return ResolveSceneDepth(texel, native_depth, false, is_distant, is_sky);
}

float FetchSolidSceneDepth(ivec2 texel, out bool is_distant, out bool is_sky) {
    return ResolveSceneDepth(texel, texelFetch(depthtex1, texel, 0).r, true, is_distant, is_sky);
}

float FetchFocusSceneDepth(ivec2 texel, out bool is_distant, out bool is_sky) {
    return ResolveSceneDepth(texel, texelFetch(depthtex2, texel, 0).r, true, is_distant, is_sky);
}

float FetchDepthUV(sampler2D native_sampler, vec2 uv, bool solid, out float native_depth, out bool is_distant, out bool is_sky) {
    native_depth = textureLod(native_sampler, uv, 0.0).r;
    float depth = native_depth;
#if defined(DISTANT_HORIZONS)
    if (native_depth >= 1.0) {
        depth = solid ? textureLod(dhDepthTex1, uv, 0.0).r : textureLod(dhDepthTex0, uv, 0.0).r;
    }
#elif defined(VOXY_ACTIVE)
    if (native_depth >= 1.0) {
        // UVs address the full native texture. Voxy allocates only the rendered rectangle.
        ivec2 texel = ivec2(floor(uv * vec2(textureSize(native_sampler, 0))));
        texel = clamp(texel, ivec2(0), textureSize(vxDepthTexOpaque, 0) - 1);
        depth = texelFetch(vxDepthTexOpaque, texel, 0).r;
    }
#endif // defined(DISTANT_HORIZONS)
    is_sky = depth >= 1.0;
    is_distant = native_depth >= 1.0 && !is_sky;
    return depth;
}

float FetchSceneDepthUV(vec2 uv, out float native_depth, out bool is_distant, out bool is_sky) {
    return FetchDepthUV(depthtex0, uv, false, native_depth, is_distant, is_sky);
}

float FetchSolidSceneDepthUV(vec2 uv, out bool is_distant, out bool is_sky) {
    float native_depth;
    return FetchDepthUV(depthtex1, uv, true, native_depth, is_distant, is_sky);
}

mat4 SceneProjectionMatrix(bool is_distant) {
#if defined(DISTANT_HORIZONS)
    if (is_distant) {
        return dhProjection;
    }
#endif // defined(DISTANT_HORIZONS)
#if defined(VOXY_ACTIVE)
    if (is_distant) {
        return vxProj;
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
        return vxProjInv;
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
        return vxProjPrev;
    }
#endif // defined(VOXY_ACTIVE)
    return gbufferPreviousProjection;
}

vec3 SceneNDCToViewSparse(vec2 ndc_xy, float ndc_z, bool is_distant) {
    mat4 inverse_projection = SceneProjectionInverseMatrix(is_distant);
    vec3 view_h = vec3(
        inverse_projection[0][0] * ndc_xy.x + inverse_projection[3][0],
        inverse_projection[1][1] * ndc_xy.y + inverse_projection[3][1],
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

float SceneInverseViewDepth(float screen_depth, bool is_distant) {
    float ndc_z = screen_depth * 2.0 - 1.0;
    mat4 inverse_projection = SceneProjectionInverseMatrix(is_distant);
    return ndc_z * inverse_projection[2][3] + inverse_projection[3][3];
}

float SceneLinearDepth(float screen_depth, bool is_distant) {
    return 1.0 / SceneInverseViewDepth(screen_depth, is_distant);
}

// Larger keys are closer. Only mixed projections need a common view-space scale.
float SceneDepthOrderKey(float screen_depth, bool is_distant) {
#if defined(DISTANT_SCENE_ACTIVE)
    return SceneInverseViewDepth(screen_depth, is_distant);
#else
    return -screen_depth;
#endif // defined(DISTANT_SCENE_ACTIVE)
}

#if defined(DISTANT_SCENE_ACTIVE)
// Sky sorts behind both projections. Ties retain the native surface.
float FetchOrderedSceneDepth(ivec2 texel, out float native_depth, out bool is_distant, out float order_key) {
    native_depth = texelFetch(depthtex0, texel, 0).r;
    bool native_empty = native_depth >= 1.0;
    float distant_depth = 1.0;
#if defined(DISTANT_HORIZONS)
    if (native_empty || texelFetch(colortex1, texel, 0).a > 0.0) {
        distant_depth = texelFetch(dhDepthTex0, texel, 0).r;
    }
#else
    if (texelFetch(colortex1, texel, 0).a > 0.0) {
        distant_depth = texelFetch(vxDepthTexTrans, texel, 0).r;
    } else if (native_empty) {
        distant_depth = texelFetch(vxDepthTexOpaque, texel, 0).r;
    }
#endif // defined(DISTANT_HORIZONS)
    float native_key = native_empty ? -1.0 : InverseViewDepthFromScreenDepth(native_depth);
    float distant_key = distant_depth >= 1.0 ? -1.0 : SceneInverseViewDepth(distant_depth, true);
    is_distant = distant_key > native_key;
    order_key = is_distant ? distant_key : native_key;
    return is_distant ? distant_depth : native_depth;
}

// A surviving tag identifies an interface that passed the distant opaque depth test.
// Only water composition needs the interface even behind a nearer native overlay.
float FetchTaggedDepth(ivec2 texel, float native_depth, bool prefer_interface, out bool is_distant) {
#if defined(DISTANT_HORIZONS)
    float interface_depth = texelFetch(dhDepthTex0, texel, 0).r;
#else
    float interface_depth = texelFetch(vxDepthTexTrans, texel, 0).r;
#endif // defined(DISTANT_HORIZONS)
    is_distant = prefer_interface || native_depth >= 1.0
        || SceneInverseViewDepth(interface_depth, true) > SceneInverseViewDepth(native_depth, false);
    return is_distant ? interface_depth : native_depth;
}
#endif // defined(DISTANT_SCENE_ACTIVE)

float FetchVisibleSceneDepth(ivec2 texel, out float native_depth, out bool is_distant, out bool is_sky) {
    native_depth = texelFetch(depthtex0, texel, 0).r;
#if defined(DISTANT_SCENE_ACTIVE)
#if defined(DISTANT_HORIZONS)
    // With no native overlay, dhDepthTex0 already contains the visible surface.
    if (native_depth >= 1.0) return ResolveSceneDepth(texel, native_depth, false, is_distant, is_sky);
#endif // defined(DISTANT_HORIZONS)
    if (texelFetch(colortex1, texel, 0).a > 0.0) {
        is_sky = false;
        return FetchTaggedDepth(texel, native_depth, false, is_distant);
    }
#endif // defined(DISTANT_SCENE_ACTIVE)
    return ResolveSceneDepth(texel, native_depth, false, is_distant, is_sky);
}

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

#endif // LIB_GEOMETRY_SCENE_DEPTH_GLSL
