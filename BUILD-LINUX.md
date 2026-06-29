# PCSX2 3D Screenshot - Linux Build Guide

## Summary

Successfully built the `feature/3d-screenshot` branch of scurest/pcsx2 on
**NixOS 25.11 (x86_64)** using GCC 14.3.0 and Qt 6.10.2.

## Quick Start

### NixOS

A `shell.nix` is provided. Enter the build shell and build:

```bash
cd /path/to/PCSX2-3D-Screenshot-Linux
nix-shell
mkdir -p build && cd build
cmake .. -DCMAKE_BUILD_TYPE=Release -DDISABLE_ADVANCE_SIMD=ON
cmake --build . -j$(nproc)
```

Binary: `build/bin/pcsx2-qt`

### Debian / Ubuntu

```bash
sudo apt install -y cmake g++ make \
  qt6-base-dev qt6-qpa-plugins libqt6svg6-dev \
  qt6-tools-dev qt6-tools-dev-tools qt6-wayland \
  libsdl2-dev \
  libpng-dev libwebp-dev liblz4-dev libzstd-dev zlib1g-dev \
  libcurl4-openssl-dev \
  libavcodec-dev libavformat-dev libavutil-dev \
  libswresample-dev libswscale-dev \
  libpcap-dev \
  libasound2-dev \
  libgl-dev libglvnd-dev \
  libvulkan-dev \
  libsoundtouch-dev libfmt-dev \
  libfreetype-dev libharfbuzz-dev \
  libsamplerate0-dev \
  libpulse-dev \
  extra-cmake-modules

mkdir -p build && cd build
cmake .. -DCMAKE_BUILD_TYPE=Release -DDISABLE_ADVANCE_SIMD=ON
cmake --build . -j$(nproc)
```

> Qt 6.10+ on Debian ships without `qpa/qplatformnativeinterface.h` (removed in Qt 6.11).
> The compatibility wrapper at `pcsx2-qt/qpa/qplatformnativeinterface.h` handles this
> automatically — no extra steps needed.

### Other distros (Fedora, Arch, etc.)

Package names vary. Key groups to install via your package manager:

| Purpose | Common package names |
|---|---|
| Build tools | `cmake`, `gcc-c++` / `g++`, `make` |
| Qt6 GUI | `qt6-qtbase-devel` / `qt6-base-dev`, `qt6-qtsvg-devel`, `qt6-qttools-devel`, `qt6-qtwayland-devel` |
| Input | `SDL2-devel` / `libsdl2-dev` |
| Textures | `libpng-devel`, `libwebp-devel`, `lz4-devel`, `libzstd-devel`, `zlib-devel` |
| Networking | `libcurl-devel`, `libpcap-devel`, `ffmpeg-devel` |
| Audio | `alsa-lib-devel`, `pipewire-devel` or `libpulse-devel` |
| GPU | `libGL-devel`, `libglvnd-devel`, `vulkan-headers` / `libvulkan-dev` |
| Misc | `fmt-devel` / `libfmt-dev`, `soundtouch-devel`, `freetype-devel`, `harfbuzz-devel`, `extra-cmake-modules` |

## Build Steps (common)

```bash
cd /path/to/PCSX2-3D-Screenshot-Linux
mkdir -p build && cd build
cmake .. \
  -DCMAKE_BUILD_TYPE=Release \
  -DDISABLE_ADVANCE_SIMD=ON \
  -DENABLE_TESTS=OFF \
  -DENABLE_GSRUNNER=OFF \
  -DUSE_VULKAN=OFF

cmake --build . -j$(nproc)
```

The binary is produced at: `build/bin/pcsx2-qt`

## CMake Flags Explained

| Flag | Value | Reason |
|---|---|---|
| `DISABLE_ADVANCE_SIMD` | ON | Forces explicit `-msse4.1` flags instead of `-march=native` (which Nix strips) |
| `ENABLE_TESTS` | OFF | Skip building test suite |
| `ENABLE_GSRUNNER` | OFF | Windows-only feature |
| `USE_VULKAN` | OFF | Optional; Vulkan renderer not needed for 3D screenshots (SW only) |

## Patches Applied

### 1. Missing `fmt/format.h` include

**File:** `pcsx2/GS/Renderers/SW/GSTextureCacheSW.cpp`

Added `#include "fmt/format.h"` — the 3D screenshot code uses `fmt::format()`
but the fork was missing this include (it compiled on MSVC due to transitive
includes).

### 2. Removed orphan `qpa/qplatformnativeinterface.h` include

**File:** `pcsx2-qt/DisplayWidget.cpp`

Removed `#include <qpa/qplatformnativeinterface.h>` — this was included but
`QPlatformNativeInterface` was never used in this file. The include was
leftover from older code.

### 3. Local compatibility header for Qt private API

**File:** `pcsx2-qt/qpa/qplatformnativeinterface.h` (new)

Created a compatibility wrapper because the `qpa/qplatformnativeinterface.h`
header was removed in Qt 6.11. The wrapper includes the Qt 6.10.2 private
header path. This is needed by `QtUtils.cpp` for `QPlatformNativeInterface`
usage (getting native display connections for X11/Wayland).

## Verification

- Binary size: ~57 MB (`build/bin/pcsx2-qt`)
- All shared library dependencies satisfied (no `not found` in `ldd`)
- Binary launches successfully with `QT_QPA_PLATFORM=offscreen`
- Graceful shutdown on SIGINT (signal handler works)

## Runtime

When running outside nix-shell, set:

```bash
export LD_LIBRARY_PATH="/nix/store/244my2zgxwabmj007911x6rj6g4095c5-qtbase-6.10.2/lib"
```

Or wrap the binary with `wrapQtAppsHook` (build-time).
