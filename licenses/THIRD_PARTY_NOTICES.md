# Third-Party Notices

[English](THIRD_PARTY_NOTICES.en.md)

本文件只声明随包分发且附带许可证义务的第三方代码与资产。主许可证见根目录 `LICENSE`（GNU GPL v3）。

## 1. DRT Bench — AgX-HSV（GPL-3.0）

`shaders/lib/color/tonemap/tonemap_agx.glsl` 移植自 [DRT Bench](https://github.com/bWFuanVzYWth/DRT) 的 `shaders/agx_hsv.wgsl`（GPL-3.0-only），本包对其做了修改。

## 2. AMD FidelityFX CAS（MIT）

`shaders/program/post/final.fragment` 中的 `CASSharpen` 是 [AMD FidelityFX CAS](https://github.com/GPUOpen-Effects/FidelityFX-CAS) 的精简 GLSL 改编（Copyright (c) 2017-2019 Advanced Micro Devices, Inc.），MIT 许可全文保留在该文件头部。

## 3. GT7 Tone Mapping（MIT）

`shaders/lib/color/tonemap/tonemap_gt7.glsl` 移植自随 SIGGRAPH 2025 课程 *Driving Toward Reality: Physically Based Tone Mapping and Perceptual Fidelity in Gran Turismo 7* 发布的官方样例 `gt7_tone_mapping.cpp`。

> gt7_tone_mapping.cpp is licensed under the MIT license.
>
> Copyright (c) 2025 Polyphony Digital Inc.
>
> Permission is hereby granted, free of charge, to any person obtaining a copy
> of this software and associated documentation files (the "Software"), to deal
> in the Software without restriction, including without limitation the rights
> to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
> copies of the Software, and to permit persons to whom the Software is
> furnished to do so, subject to the following conditions:
>
> The above copyright notice and this permission notice shall be included in all
> copies or substantial portions of the Software.
>
> THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
> IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
> FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
> AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
> LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
> OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
> SOFTWARE.

来源：<https://blog.selfshadow.com/publications/s2025-shading-course/pdi/supplemental/gt7_tone_mapping.cpp>

## 4. OpenDRT（GPL-3.0）

`shaders/lib/color/tonemap/tonemap_opendrt.glsl` 与 `shaders/lib/color/tonemap/tonemap_opendrt_presets.glsl` 移植自 Jed Smith 的 [OpenDRT](https://github.com/jedypod/open-display-transform) v1.1.0 `display-transforms/opendrt/OpenDRT.dctl`（GPL-3.0），本包对其做了修改。

## 5. UE SkyAtmosphere 透射率 LUT（MIT）

`shaders/lib/atmosphere/lut/transmittance.glsl` 的透射率 LUT 采样方案与 UV 参数化（`GetTransmittanceLUTUV`）移植自 Sebastien Hillaire 的 UE SkyAtmosphere 实现（[github.com/sebh/UnrealEngineSkyAtmosphere](https://github.com/sebh/UnrealEngineSkyAtmosphere)，Copyright (c) 2020 Epic Games, Inc.）。

> MIT License
>
> Copyright (c) 2020 Epic Games, Inc.
>
> Permission is hereby granted, free of charge, to any person obtaining a copy
> of this software and associated documentation files (the "Software"), to deal
> in the Software without restriction, including without limitation the rights
> to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
> copies of the Software, and to permit persons to whom the Software is
> furnished to do so, subject to the following conditions:
>
> The above copyright notice and this permission notice shall be included in all
> copies or substantial portions of the Software.
>
> THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
> IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
> FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
> AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
> LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
> OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
> SOFTWARE.

## 6. NASA Deep Star Maps 2020（公有领域）

`shaders/textures/starmap_2020_4k_logluv32.png` 与 `shaders/textures/starmap_2020_256x128_logluv32.png` 源自 NASA SVS #4851 "Deep Star Maps 2020"。

> Image credit: NASA's Scientific Visualization Studio / ESA-ESO-Sky-Survey
> 来源：<https://svs.gsfc.nasa.gov/4851/>

## 7. ACES Fitted (MIT)

`shaders/lib/color/tonemap/tonemap_aces_fitted.glsl` is adapted from Stephen Hill's ACES fit in
[BakingLab/ACES.hlsl](https://github.com/TheRealMJP/BakingLab/blob/master/BakingLab/ACES.hlsl).
Copyright (c) 2016 MJP. The full MIT license is retained in that file.

## 8. GT-VBGI 屏幕空间 GI（CC0 1.0）

`shaders/program/deferred/gi_history.fragment` 的屏幕空间可见性位掩码 GI 移植自 Mirko Salm 的 GT-VBGI 参考实现（Shadertoy：<https://www.shadertoy.com/view/XcdBWf>）。该源码以 CC0 1.0 Universal 与 MIT 双许可发布，本包依据 CC0 1.0 Universal 使用：<https://creativecommons.org/publicdomain/zero/1.0/>

## 9. AMD FidelityFX LPM（MIT）

`shaders/lib/color/tonemap/tonemap_lpm.glsl` 改编自 AMD FidelityFX LPM `ffx-lpm/ffx_lpm.h`（[GPUOpen-Effects/FidelityFX-LPM](https://github.com/GPUOpen-Effects/FidelityFX-LPM)，版本 1.20200225，提交 `ed6ecd5b8963d2ec24603809b90ecfa00a1c3614`）。本包使用 `LPM_CONFIG_709_709` 与官方示例的观感设置。

> MIT License
>
> Copyright (c) 2017-2019 Advanced Micro Devices, Inc. All rights reserved.
>
> Permission is hereby granted, free of charge, to any person obtaining a copy
> of this software and associated documentation files (the "Software"), to deal
> in the Software without restriction, including without limitation the rights
> to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
> copies of the Software, and to permit persons to whom the Software is
> furnished to do so, subject to the following conditions:
>
> The above copyright notice and this permission notice shall be included in all
> copies or substantial portions of the Software.
>
> THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
> IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
> FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
> AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
> LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
> OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
> SOFTWARE.

## 10. AgX look 预设（MIT）

`shaders/lib/color/tonemap/tonemap_agx.glsl` 的 Golden 与 Punchy look 参数取自 Benjamin Wrensch 的 "Minimal AgX Implementation"（IOLITE，2023；<https://iolite-engine.com/blog_posts/minimal_agx_implementation>）。

> MIT License
>
> Copyright (c) 2024 Missing Deadlines (Benjamin Wrensch)
>
> Permission is hereby granted, free of charge, to any person obtaining a copy
> of this software and associated documentation files (the "Software"), to deal
> in the Software without restriction, including without limitation the rights
> to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
> copies of the Software, and to permit persons to whom the Software is
> furnished to do so, subject to the following conditions:
>
> The above copyright notice and this permission notice shall be included in all
> copies or substantial portions of the Software.
>
> THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
> IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
> FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
> AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
> LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
> OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
> SOFTWARE.

## 11. Sundial-Lite terrain parallax (GPL-3.0)

The terrain parallax code in `shaders/lib/material/terrain_parallax.glsl` and
the UV range calculation in `shaders/program/gbuffer/opaque_gbuffer.vertex`
are adapted from [Sundial-Lite](https://github.com/GeForceLegend/Sundial-Lite),
Copyright (C) 2026 GeForceLegend, under GNU GPL v3.0.
