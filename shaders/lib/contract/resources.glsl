#ifndef LIB_CONTRACT_RESOURCES_GLSL
#define LIB_CONTRACT_RESOURCES_GLSL

#include "/lib/contract/settings.glsl"

// Buffer map plus the Iris format/clear directives for every attachment.
// shaders.properties carries the customTexture formats and blend state, not these.
//
//   colortex0   R11F_G11F_B10F   deferred1 writes direct RGB + emission (scene
//                                AP1) to the non-selected side (sky discards);
//                                the pass flip promotes it; deferred5 writes
//                                completed scene AP1 color; with CAS,
//                                composite22 writes the tonemapped display-linear
//                                Rec.709 color
//   colortex1   RGBA8            GBuffer: albedo sRGB / aux byte. With a distant
//                                renderer, the other side carries the distant
//                                surface packet after deferred5 (DH) or deferred6
//                                (Voxy). A is 16 for water, 255 for other
//                                surfaces. Native water clears A.
//   colortex2   RGBA8            Voxy translucent capture: straight sRGB color
//                                and opacity before deferred6. Afterwards: water
//                                tangent normal XY as signed-square-root 8-bit
//                                codes in RG, B dithered sky lightmap for every
//                                translucent surface, A raw translucent material
//                                ID (0 = none, 16 = water, 17 = ice)
//   colortex3   R11F_G11F_B10F   Unblurred demodulated reflection mean, direct RGB
//                                in scene basis
//   colortex4   RGBA8            Main: geometric world normal RG + lightmap BA;
//                                alt: weather sheet (scene RGB), selected after deferred5
//   colortex5   R11F_G11F_B10F   Persistent scene history H (scene RGB); deferred1
//                                writes the caustic BRDF to W (suppressed flip,
//                                geometry texels only); composite flips expose W
//                                then H; optional SSR mips only on H.
//   colortex6   RGBA16UI         SSR depth16/rough8/selector8/unused8/age5/state3/
//                                log-variance16; no historical normal or M
//   colortex7   RG16             Half-res AO history: R packs AO10/age6;
//                                G stores squared-depth FP16 bits normalized by
//                                the unified native, DH and Voxy range; deferred4 flip
//   colortex8   RGB16F           Cloud history frame (primary, sky, T)
//                                on sky pixels; uimg_clouds_age = 255 marks every
//                                texel without cloud data; deferred5 accumulates and composes
//   shadowcolor0 RGBA8           RSM: RGB565 AP1 reflectance (RG), oct8 shadow-view normal (BA)
//   colortex9   RGB16F           Half-res unblurred temporal GI irradiance in
//                                scene RGB, including uncovered SH; deferred4 flip history
//   colortex10  RGBA16F          Half-res GI history: oct6 normal/change count,
//                                luminance second moment, view depth,
//                                packed real age/receiver selector/source
//   colortex11  RGBA16          Opaque surface: RG oct8 world shading normal;
//                                B rough8/selector8, A emission8/AO8, UNORM16 pairs.
//                                DH and Voxy translucency write premultiplied FP16 RGB
//                                bits and UNORM16 opacity (DH after deferred5, Voxy in
//                                deferred6) until composite1.
//                                after composite2 R carries the grayscale fog
//                                transmittance that display bloom mixing reads
//   colortex12  RGBA16F          Sequential workspace:
//                                deferred_b alt = low-res cloud current frame
//                                (signal RGB + traced flag in A)
//                                between deferred_pre and deferred5's default flip;
//                                deferred5 consumes it and clears its draw-buffer
//                                side for translucency; translucent premultiplied-over
//                                native color + alpha (scene RGB) lives there, then
//                                1. composite1 refracts, fogs and composites translucency;
//                                   composite2 still reads A for underwater sky fog coverage
//                                2. optional DOF (scene-basis HDR RGB, 1/z; hand=-1)
//                                3. bloom pyramid workspace, then the half-resolution combine into mip 1 (scene-basis RGB)
//   colortex13  RG8              Voxy translucent capture metadata: R high nibble
//                                block light, low nibble sky light; G 0 empty, 1-6
//                                water face+1, 7-12 generic face+7. Cleared every
//                                frame and expires after deferred6.
//
// TAAU uses a cropped lower-left scene rectangle through composite3, then
// composite4 restores display-sized colortex0/5.

/*
// Format declarations. Iris reads them as raw source text even inside a block
// comment (the format names are not GLSL identifiers), so every line stays at
// column zero.
const int colortex0Format  = R11F_G11F_B10F;
const int colortex1Format  = RGBA8;             // albedo sRGB / aux byte (LabPBR B, built-in material SSS, plant fallback, or particle prior)
const int colortex2Format  = RGBA8;
const int colortex3Format  = R11F_G11F_B10F;
const int colortex4Format  = RGBA8;            // geometric world normal (octahedral RG) + lightmap
const int colortex5Format  = R11F_G11F_B10F;
const int colortex6Format  = RGBA16UI;
const int colortex7Format  = RG16;
const int colortex8Format  = RGB16F; // cloud: primary/sky weights, T; uimg_clouds_age 255 marks not-cloud
const int colortex9Format  = RGB16F; // half-res temporal irradiance (deferred4)
const int colortex10Format = RGBA16F; // half-res GI geometry/age history (deferred4)
const int colortex11Format = RGBA16;          // normalized opaque surface packet
const int colortex12Format = RGBA16F;
const int shadowcolor0Format = RGBA8;
*/
#if defined(VOXY_ACTIVE)
/*
const int colortex13Format = RG8;
*/
#endif // defined(VOXY_ACTIVE)

// -- Clear flags --
// true = cleared each frame before shader writes. false = carry data across frames.
const bool colortex0Clear  = false;
const bool colortex1Clear  = false;
const bool colortex2Clear  = false;
const bool colortex3Clear  = false;
const bool colortex4Clear  = true;    // weather alt must start transparent
const bool colortex5Clear  = false;
const bool colortex6Clear  = false;
const bool colortex7Clear  = false;
const bool colortex8Clear  = false;   // persistent cloud history
const bool colortex9Clear  = false;
const bool colortex10Clear = false;
const bool colortex11Clear = false;
// colortex12 hands one buffer forward through the frame; every reader overwrites
// its region first, and Iris still clears on allocation and resize.
const bool colortex12Clear = false;
#if defined(VOXY_ACTIVE)
const bool colortex13Clear = true;
const vec4 colortex13ClearColor = vec4(0.0, 0.0, 0.0, 0.0);
#endif // defined(VOXY_ACTIVE)

#endif // LIB_CONTRACT_RESOURCES_GLSL
