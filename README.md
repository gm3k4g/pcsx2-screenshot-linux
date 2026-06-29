# PCSX2 — Linux 3D Screenshot Edition

Native Linux build of [scurest/pcsx2](https://github.com/scurest/pcsx2/tree/feature/3d-screenshot) `feature/3d-screenshot` branch.
Captures per-triangle vertex data from the **Software renderer** and exports `.obj` + `.mtl` + `.png` texture files.

- **Software renderer required** (Settings → Graphics → Renderer → Software)
- Hotkey: **Shift+F8** or **Tools → Save Single Frame GS Dump**

## Linux Build

Built on **NixOS 25.11** with GCC 14.3, Qt 6.10.2, CMake 4.1.
See [BUILD-LINUX.md](./BUILD-LINUX.md) for full build steps, dependencies per distro, and patches.

### Quick Start

**NixOS:**
```bash
cd /path/to/PCSX2-3D-Screenshot-Linux
nix-shell --run './build/bin/pcsx2-qt'
```

**Debian/Ubuntu (after installing deps — see BUILD-LINUX.md):**
```bash
cd /path/to/PCSX2-3D-Screenshot-Linux
./build/bin/pcsx2-qt
```

### Output

3D screenshots land in `~/snaps/screenshots_3d/<GAME_NAME>/` as:
- `shot_xxxx.obj` / `shot_xxxx.mtl` — mesh (vertex positions, UVs, vertex colors)
- `_xxxx.png` — per-texture PNG files

## Requirements

- PS2 BIOS dump
- PS2 game ISO or disc
- **Software renderer** (the 3D screenshot hook only fires in SW mode)

## Project Details

This is a fork of [PCSX2/pcsx2](https://github.com/PCSX2/pcsx2) (GPL-3.0+).
