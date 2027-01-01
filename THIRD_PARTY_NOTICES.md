# Third-party notices

Mine-imator's original source code is available under the [MIT License](LICENSES/MIT.txt).
The combined executable is distributed under [GNU GPL version 3 only](LICENSES/GPL-3.0-only.txt).
See [LICENSE](LICENSE) for the scope of each grant. Independently supplied
libraries, tools and assets retain their own terms.

The [Mine-imator repository](https://github.com/stuffbydavid/Mine-imator)
contains the build scripts and instructions. For an executable release,
use the corresponding source revision and dependency versions supplied
by its distributor.

## Minecraft assets

**Mine-imator is not an official Minecraft product. It is not approved by or associated with Mojang or Microsoft.**

Minecraft and its game assets are the property of Mojang AB and Microsoft
Corporation. This includes the Minecraft textures, models and block definitions in `GmProject/datafiles/Data/Minecraft/26.4.zip`.
The matching `26.4.midata` contains Mine-imator's configuration for those
assets. The same ownership and licensing distinctions apply to other versions
in `GmProject/datafiles/Data/Minecraft/` and to installed copies in `Data/Minecraft/`.

## External libraries

### Qt 5.15.19

Copyright The Qt Company Ltd. and other Qt contributors.
Mine-imator statically links Qt Core, Gui, Widgets, Network and platform
plugins from [Qt Base](https://code.qt.io/cgit/qt/qtbase.git/tree/?id=c68297f66533200c9ff626b056d096c78b4b94db).
The setup scripts use the Qt 5 tag `v5.15.19-lts-lgpl`. For the combined
program, Mine-imator uses Qt's [GPLv3](LICENSES/GPL-3.0-only.txt) option.
Qt also offers [LGPLv3](LICENSES/LGPL-3.0.txt) for applicable components.

Qt includes third-party code and data. The [Qt component notices](LICENSES/Qt/ThirdParty.txt)
contain copyright statements and license terms from this Qt Base revision.
The exact set linked depends on the platform and configuration.

| Component | Version | License used |
| --- | --- | --- |
| zlib | 1.3.1 | zlib |
| libpng | 1.6.47 | PNG Reference Library licenses |
| libjpeg-turbo | 3.1.0 | IJG and BSD-3-Clause |
| FreeType | 2.13.3 where bundled | FreeType Project License |
| HarfBuzz-NG | 11.1.0 | MIT |
| PCRE2 and its SLJIT compiler | 10.45 | BSD-3-Clause with PCRE2 exception and BSD-2-Clause |
| double-conversion | 3.1.5 | BSD-3-Clause |
| TinyCBOR | 0.6.1 | MIT |
| Pixman routines | 0.17.12 | MIT |

This software is based in part on the work of the Independent JPEG Group.
Portions of this software are copyright © 1996–2024 The FreeType Project
(www.freetype.org). All rights reserved.

### FFmpeg 5.1.10

Copyright the FFmpeg developers. Mine-imator uses
[FFmpeg](https://ffmpeg.org/releases/ffmpeg-5.1.10.tar.xz) for media
decoding and encoding through libavcodec, libavformat, libavutil,
libswresample and libswscale. The supplied builds enable `--enable-gpl`
and `--enable-libx264`, making this configuration GPL-2.0-or-later.
Mine-imator uses the version 3 option for the combined work.

See [FFmpeg's licensing notes](LICENSES/FFmpeg/LICENSE.md),
[GPLv2](LICENSES/GPL-2.0.txt), [GPLv3](LICENSES/GPL-3.0-only.txt),
[LGPLv2.1](LICENSES/LGPL-2.1.txt) and [LGPLv3](LICENSES/LGPL-3.0.txt).

### OpenSSL 3.5.10 LTS

Copyright the OpenSSL Project Authors. Qt Network uses statically linked
[OpenSSL 3.5.10](https://github.com/openssl/openssl/tree/openssl-3.5.10)
on Windows and Linux under the [Apache License 2.0](LICENSES/Apache-2.0.txt).
The macOS build uses Apple's SecureTransport.

### x264 0.165

Copyright © 2003–2025 the x264 project. FFmpeg uses this H.264 encoder
from [revision 0480cb05](https://code.videolan.org/videolan/x264/-/commit/0480cb05fa188d37ae87e8f4fd8f1aea3711f7ee).
The source is licensed under [GPLv2](LICENSES/GPL-2.0.txt) or later.
Mine-imator uses [GPLv3](LICENSES/GPL-3.0-only.txt) for the combined work.

### Assimp 6.0.6

Copyright (c) 2006-2026, assimp team. Mine-imator statically links the
[Open Asset Import Library](https://github.com/assimp/assimp/tree/v6.0.6)
under the [BSD 3-Clause License](LICENSES/Assimp/LICENSE.txt). The build
enables glTF (including GLB), FBX and OBJ import and uses Qt's zlib.
See the [Assimp component notices](LICENSES/Assimp/ThirdParty.txt) for
the bundled dependencies.

The source archive in `CppProject/External/Sources/assimp-6.0.6-src.tar.gz`
omits the upstream `test/models` and `test/models-nonbsd` directories.

### Zstandard 1.5.7

Copyright Meta Platforms, Inc. and affiliates.
[Zstandard](https://github.com/facebook/zstd/tree/v1.5.7) provides compression.
Mine-imator uses its [BSD-3-Clause](LICENSES/Zstandard.txt) option.

### OpenAL Soft 1.24.3

[OpenAL Soft](https://github.com/kcat/openal-soft/tree/1.24.3) provides audio
playback. Copyright the OpenAL Soft authors. Its library code is licensed
under the [GNU Library GPL version 2](LICENSES/LGPL-2.0.txt) or later.
The source distribution includes [fmt 11.1.1](LICENSES/OpenAL-Soft/fmt.txt)
under MIT with an optional exception and a
[modified PFFFT](LICENSES/OpenAL-Soft/PFFFT.txt) under BSD-style terms.

### libzip 1.11.4

Copyright © 1999–2020 Dieter Baron and Thomas Klausner.
[libzip](https://libzip.org/download/libzip-1.11.4.tar.gz) handles ZIP archives
under the [BSD-3-Clause license](LICENSES/libzip.txt).

### TinyBVH 1.9.1, modified

Copyright © 2024–2026 Jacco Bikker / Breda University of Applied Sciences.
The ray-casting code uses [TinyBVH](https://github.com/jbikker/tinybvh/tree/143e8a192c684e030b206a89f825c479e922f774)
under the [MIT License](LICENSES/TinyBVH.txt).

Mine-imator modified `CppProject/External/Sources/tinybvh/tiny_bvh_base.h`
in two places.

- Added `Ray::cullBackfaces`, disabled by default, so individual rays can opt into backface culling.
- Updated `BVHBase::TriHit` to reject triangles whose geometric normal has a nonnegative dot product with the ray direction when culling is enabled. This covers both intersection and occlusion tests that use the shared routine.

### SimplexNoise1234

Stefan Gustavson wrote the bundled 2003–2005 implementation and released it
into the public domain in February 2011. See the
[author's declaration](LICENSES/SimplexNoise1234.txt).

## Platform libraries

### OpenMP

- **Windows** includes Microsoft's `vcomp140.dll` version 14.28.29913.0
  for Win32 and 14.32.31326.0 for Win64. Microsoft retains its rights to
  these runtimes. See the Visual Studio [2019](https://learn.microsoft.com/visualstudio/releases/2019/redistribution)
  and [2022](https://learn.microsoft.com/visualstudio/releases/2022/redistribution) redistribution terms.
- **Linux** bundles LLVM OpenMP 10.0.0 (`libomp.so.5`).
- **macOS** uses the bundled Intel Mac `libomp.dylib` (library version 5.0.0)
  or Homebrew's installed libomp on Apple silicon. The dylib version is
  separate from the LLVM release number.

LLVM OpenMP is distributed under [Apache-2.0 with LLVM exceptions](LICENSES/LLVM-OpenMP.txt).

### Linux desktop libraries

These are the Ubuntu 20.04 package versions matching the bundled ELF build IDs.
The linked files contain each package's copyright and MIT/X11-style notices,
including separate terms for packaging where applicable.

| Libraries | Package version | Notices |
| --- | --- | --- |
| libxcb-xinerama, libxcb-xkb | 1.14-2 | [libxcb](LICENSES/Linux/libxcb.txt) |
| libxkbcommon, libxkbcommon-x11 | 0.10.0-1 | [libxkbcommon](LICENSES/Linux/libxkbcommon.txt) |
| libxcb-util | 0.4.0-0ubuntu3 | [xcb-util](LICENSES/Linux/libxcb-util1.txt) |
| libxcb-icccm | 0.4.1-1.1 | [xcb-util-wm](LICENSES/Linux/libxcb-icccm4.txt) |
| libxcb-image | 0.4.0-1build1 | [xcb-util-image](LICENSES/Linux/libxcb-image0.txt) |
| libxcb-keysyms | 0.4.0-1build1 | [xcb-util-keysyms](LICENSES/Linux/libxcb-keysyms1.txt) |
| libxcb-render-util | 0.3.9-1build1 | [xcb-util-renderutil](LICENSES/Linux/libxcb-render-util0.txt) |
| libmtdev | 1.1.5-1.1 | [mtdev](LICENSES/Linux/libmtdev1.txt) |

## Fonts

The fonts in `GmProject/datafiles/Data/Fonts/` are distributed under the
[SIL Open Font License 1.1](LICENSES/Fonts/OFL-1.1.txt).

| Typeface | Version | Copyright |
| --- | --- | --- |
| Noto Sans Regular, SemiBold and Bold | 2.000 | 2015 Google Inc. |
| Noto Mono Regular | 1.00 | 2007 Google Inc. |
| Rubik Medium and Bold | 2.101 | 2015 The Rubik Project Authors |

## Build tools

- [jom 1.1.7](https://github.com/qt-labs/jom/tree/v1.1.7) is the parallel
  make tool bundled for building Qt on Windows. See its [GPLv3 license](LICENSES/Tools/jom.txt)
  and the [Qt Company GPL Exception 1.0](LICENSES/Tools/Qt-GPL-exception.txt).
- [Shady.gml 1.4.0](https://github.com/KeeVeeGames/Shady.gml/tree/1.4.0)
  is the GameMaker shader preprocessor. Copyright © 2024 MusNik.
  See its [MIT License](LICENSES/Tools/Shady.gml.txt).

## Tone mapping

### MIT-licensed adaptations

The shader in `GmProject/shaders/common_color` uses the following references.

| Curve | Source | Copyright and license |
| --- | --- | --- |
| ACES fit by Stephen Hill | [BakingLab](https://github.com/TheRealMJP/BakingLab/blob/master/BakingLab/ACES.hlsl) | [2016 MJP](LICENSES/Shaders/BakingLab.txt) |
| Uchimura | [GT-ToneMapping](https://github.com/yaoling1997/GT-ToneMapping) | [2023 yaoling1997](LICENSES/Shaders/GT-ToneMapping.txt) |
| John Hable's Uncharted 2 curve | [tonemapper](https://github.com/tizian/tonemapper) | [2022 Tizian Zeltner](LICENSES/Shaders/tonemapper.txt) |
| GT7 analytical SDR curve | [Polyphony Digital implementation in Filament](https://github.com/google/filament/blob/main/filament/src/ToneMapper.cpp) | [2025 Polyphony Digital Inc.](LICENSES/Shaders/GT7.txt) |

### AgX and AgX Punchy

The shader in `GmProject/shaders/common_tonemap_agx` is adapted from Google
Filament's `ToneMapper.cpp` implementation and has been modified for GLSL,
Mine-imator's linear Rec. 709 input, and Shady shader-library integration.

Copyright 2021 The Android Open Source Project. Licensed under the Apache
License, Version 2.0.

Source: https://github.com/google/filament/blob/main/filament/src/ToneMapper.cpp

### PBR Neutral

The shader in `GmProject/shaders/common_tonemap_pbr_neutral` is adapted from
the Khronos PBR Neutral reference implementation and has been modified for
Mine-imator's naming, formatting, and Shady shader-library integration.

Copyright 2023 The Khronos Group Inc. Licensed under the Apache License,
Version 2.0.

Source: https://github.com/KhronosGroup/ToneMapping/blob/main/PBR_Neutral/pbrNeutral.glsl

The full Apache License 2.0 text is available at
[LICENSES/Apache-2.0.txt](LICENSES/Apache-2.0.txt).
