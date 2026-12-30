# Vibroscat

[English](README.md) | [简体中文](README.zh-CN.md)

Vibroscat is a shaderpack for Iris. It renders a natural day and night sky,
layered volumetric clouds, clear water, soft shadows, and physically based
materials including built-in PBR for vanilla terrain, with a restrained filmic
finish while keeping Minecraft's block-shaped look.

## Development status

Vibroscat is in beta; the current release is Beta V0.4.0. The Overworld,
Nether, and End are supported, but individual effects and settings are still
being tuned, and releases may change or remove options.

## Screenshots

![Savanna landscape with volumetric clouds, clear water, and soft daylight](screenshots/scene1-sky.jpg)

![Underwater seabed with caustics, water fog, and sunlight shafts](screenshots/scene3-water.jpg)

![Layered clouds and cirrus streaks in a blue sky](screenshots/scene4-clouds.jpg)

All screenshots were captured in game at 2560 pixels wide with the default
Vibroscat profile.

## Features

### Sky and clouds

- Physically based atmosphere with spectral sky integration, precomputed
  transmittance and multiple-scattering LUTs, and a horizon haze band
- Sun, moon, and a 4K NASA star map with adjustable brightness and contrast,
  bright-star boost, and a Milky Way glow that also shows through clouds and
  in the clouded reflection environment
- Volumetric clouds with wind, erosion detail, multiple scattering, temporal
  upscaling from full to quarter resolution, and continuous or checkerboard
  reconstruction; optional cloud shadows follow the moving cover
- A separate cirrus layer with its own wind speed and silver-lining lighting

### Lighting and shadows

- PCSS soft shadows with contact shadows, thickness-based subsurface
  scattering with distant screen-space SSS shadows, and a cave light-leak fix
- Global illumination: screen-space (SSGI) or reflective shadow map (RSM)
  bounce light at half resolution, with temporal denoising, guided upsampling,
  and optional directional sky light
- Ambient occlusion: vanilla vertex AO or screen-space GTAO with temporal
  history
- Vanilla block light with adjustable brightness and tint, held-item light,
  night-vision lift, and Nether ambient light including a virtual lava
  contribution
- Temporal antialiasing (TAA), with optional temporal upscaling (TAAU) at a
  50-85% render scale

### Water

- Waves with parallax occlusion mapping, screen-space reflections,
  refraction, caustics at three quality levels, underwater fog, and
  underwater volumetric light shafts
- Adjustable water fog scattering and extinction coefficients

### Materials and reflections

- Built-in PBR for vanilla terrain: fitted roughness, optional metallic
  response and selective emission from the vanilla textures, with whole-block
  subsurface scattering and a waxy sheen where a fitted SSS strength applies
- LabPBR and oldPBR resource-pack materials
- Screen-space reflections for solid surfaces with temporal denoising,
  bisection refinement and roughness filtering. Choose Off, Environment
  or Environment + SSR under Reflections. Water, ice and glass share a
  separate SSR switch.

### Weather, plants, and worlds

- Rain wetness on exposed ground, with optional puddles and raindrop ripples,
  drying after the rain
- Exponential height fog with volumetric light and separate day, twilight,
  night, and rain densities; distance fog; Nether haze; and camera and
  status fog for blindness, darkness, lava, and powder snow
- Wind-swayed grass, flowers, crops, and leaves whose shadows move with them
- Overworld, Nether, and End support

The Nether uses biome-tinted ambient light, a virtual lava lower hemisphere,
and analytic haze, with sun shadows disabled and RSM GI mapped to no GI. The
End uses a rotating supernova panorama with spectral atmospheric scattering, a
spherical-harmonic ambient environment, altitude-matched dust haze, and native
Iris shadows.

### Image and post-processing

- Auto exposure with adjustable target, adaptation, and maximum exposure,
  plus a Purkinje low-light color fade
- Bloom with optional fog and underwater blending, depth of field, motion
  blur, and AMD FidelityFX CAS sharpening
- Stylized AgX Fit and AgX Base Fit share grading presets and custom
  ASC-CDL controls. OpenDRT offers selectable presets, while OpenDRT
  Standard Fit uses a fixed look and tone curve.
- Other tone mapping options include ACES Hill Fit, ACES Narkowicz Fit,
  ACES 2 Fit (100-nit Rec.709), AMD LPM, GT7 (the default), Uchimura,
  Hable Filmic and Hejl 2015.
- Debanding dither for smooth sky, fog, and shadow gradients

## Requirements

- Minecraft Java Edition 26.2 with Fabric Loader 0.19.x, plus matching Iris
  and Sodium releases for that game version; Iris is required and OptiFine is
  not supported
- Java 21
- A GPU with an up-to-date driver supporting OpenGL 4.3 or newer; the pack
  uses compute shaders, custom images, SSBOs, and reversed culling

## Performance

Vibroscat is developed and tested on an NVIDIA GeForce RTX 5070 Ti Laptop GPU
running Windows. Four quality profiles are built in: Performance, Balanced
(Recommended), Quality, and Ultra. The default settings equal the Balanced
profile; if the frame rate is too low, select a lower profile.

## Installation

1. Put the release archive in the `shaderpacks` folder. Iris reads the
   archive directly; if you extract it instead, keep the `shaders` folder at
   the top level of the extracted Vibroscat folder.
2. Select Vibroscat in the Iris shader-pack menu.
3. Choose a quality profile in Shader Pack Settings. The default settings
   equal the Balanced profile.

### PBR resource packs

The default PBR Mode is Built-in PBR, which synthesizes terrain materials from
the vanilla textures. To use a PBR resource pack, select PBR Resource Pack in
PBR Mode on the main settings screen, then open Materials and set PBR Format
to LabPBR or oldPBR to match your pack. No PBR uses a
neutral reflectance and adds no synthesized emission. Resource-pack normal and
specular maps are read only in PBR Resource Pack mode; Built-in PBR and No PBR
sample neither. The first-person hand keeps the neutral material unless Hand PBR
is enabled under Materials in PBR Resource Pack mode, where it
reads its resource-pack normal and specular maps and participates in the
selected reflection mode.

The built-in PBR table covers the terrain blocks added in Minecraft 26.3 and
26.4, including the new ice, snow, calcite, and poplar variants.

Metallic Blocks is off by default. In Built-in PBR mode, open Materials,
then Built-in Materials, and enable Metallic Blocks to give iron, gold,
netherite, raw metal blocks, copper and anvils a metallic finish.

For terrain texture parallax, select PBR Resource Pack in PBR Mode. In
Materials, set PBR Format to LabPBR and choose a Terrain Parallax mode.
The default is Off. Quality profiles preserve this choice. Each mode has
its own depth and normal controls under Parallax Settings. A depth of 1.0
allows a recess of 0.2 blocks on solid and cutout terrain with height maps.

- Smooth Parallax samples a continuous height field along the view ray.
- Voxel Stepping preserves individual texel walls. Choose the resource pack
  map on every face, the map on top with stepped side normals (default),
  or flat face normals throughout.
- Analytic Smooth Parallax solves for the first intersection in each
  bilinear cell. Raise Maximum Trace Cells (default 32) for shallow viewing
  angles. If the limit is reached, the original texture appears.

Both smooth modes use the height gradient by default and can use the
resource pack normal map instead. Analytic Smooth Parallax reads a height
byte of zero as maximum depth. The other modes treat it as flat.

Settings saved for the old shared Height Scale and height-normal toggle do not carry
over. Set the per-mode values once. If your saved settings enabled the old
terrain parallax switch, select Smooth Parallax once to restore that mode.

## License

Vibroscat is released under GPL-3.0. See [LICENSE](LICENSE) and the
[third-party notices](licenses/THIRD_PARTY_NOTICES.en.md).
