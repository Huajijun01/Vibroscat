# Vibroscat

[English](README.md) | [简体中文](README.zh-CN.md)

Vibroscat is a shaderpack for Iris. It renders natural daylight, layered
volumetric clouds, clear water, and soft shadows with a restrained filmic
finish, while keeping Minecraft's block-shaped look.

## Development status

Vibroscat is in early development; the current release is Alpha V0.4.11. Many
effects are unfinished, settings are incomplete, and versions may break
compatibility with each other.

## Screenshots

![Savanna landscape with volumetric clouds, clear water, and soft daylight](screenshots/scene1-sky.jpg)

![Underwater seabed with caustics, underwater fog, and sun shafts](screenshots/scene3-water.jpg)

![Layered volumetric clouds and atmospheric sky](screenshots/scene4-clouds.jpg)

All screenshots were captured in game at 2560 pixels wide with the default
Vibroscat profile.

## Effects

- Layered volumetric clouds with wind, sunlight, and optional cloud shadows
  that track the moving cloud cover
- Day/night sky with sunsets, moonlight, stars, and a Milky Way that shows
  through clouds and in reflections, plus horizon haze
- Exponential height fog with light shafts; density varies with day, twilight,
  night, and rain
- Camera and status fog for blindness, pulsing darkness, lava, and powder snow
- Clear water with waves, reflections, refraction, caustics, underwater fog,
  and underwater sun shafts
- Rain that wets exposed ground, with optional puddles and ripples, then dries
- Soft sun shadows with contact detail, ambient occlusion, and light passing
  through foliage
- Wind-swayed grass and foliage with matching shadows
- Selectable global illumination: none, screen-space (SSGI), or reflective
  shadow map (RSM) GI
- Reflections on solid surfaces, with built-in PBR for vanilla terrain: a
  per-pixel default fit for every block plus categorized metals, gems, polished
  stone, wood, ice, obsidian, light sources and grass, plus waxy-sheen fits
  for tree leaves; LabPBR (default) and oldPBR material maps for resource
  packs
- TAA antialiasing, plus optional temporal upscaling (TAAU) at a 50-85% render
  scale
- Automatic exposure, bloom with optional fog and underwater glow, depth of
  field, motion blur, sharpening, and selectable tone mapping

Vibroscat shades the Overworld, Nether and End. Nether rendering uses biome-tinted
ambient light, a virtual lava lower hemisphere folded into the sky
spherical-harmonic environment and shaped by ambient occlusion and
directional SSGI sky visibility, and analytic haze with the existing material, block-light
and post-processing pipelines. RSM GI maps to no GI in the Nether.
The End uses a supernova panorama with spectral atmospheric scattering, spherical-harmonic ambient light and native Iris shadows.

## Requirements

- Minecraft Java Edition 26.2 with Fabric Loader 0.19.x, and matching Iris and
  Sodium builds
- Java 21
- A GPU with an up-to-date driver supporting OpenGL 4.3 or newer (the pack
  uses compute shaders and SSBOs)

## Performance

Vibroscat is developed and tested on an NVIDIA GeForce RTX 5070 Ti Laptop GPU
(Windows). Four quality profiles (Performance, Balanced, Quality, Ultra) are
built into the settings, and the defaults equal Balanced. If the frame rate is
too low, pick a lower profile.

## Installation

Download the release archive and place it in the `shaderpacks` directory. Keep
the archive intact, or extract it so that `shaders` is directly inside the
Vibroscat folder. Select Vibroscat from the Iris shader-pack menu, then choose
a quality profile in Shader Pack Settings.

Using a resource pack with PBR textures? Set Materials → Terrain Material
Source → Resource Pack and pick the matching Resource Pack Format. The default
Integrated source synthesizes terrain materials from the vanilla textures;
Basic gives neutral terrain reflectance with no synthesized emission.

## License

Vibroscat is released under GPL-3.0. See [LICENSE](LICENSE) and
[third-party notices](licenses/THIRD_PARTY_NOTICES.en.md).
