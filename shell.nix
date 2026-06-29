{ pkgs ? import <nixpkgs> {} }:

with pkgs;

mkShell {
  buildInputs = [
    cmake
    extra-cmake-modules
    pkg-config
    zip
    curl.dev
    ffmpeg.dev
    gtk3.dev
    libaio
    libbacktrace
    libpcap
    libwebp
    libxrandr.dev
    lz4.dev
    qt6.qtbase.dev
    qt6.qtsvg.dev
    qt6.qttools.dev
    qt6.qtwayland.dev
    SDL2.dev
    libpng.dev
    zlib.dev
    freetype.dev
    harfbuzz.dev
    fmt
    libsamplerate
    alsa-lib.dev
    pipewire
    libGL.dev
    libglvnd.dev
    vulkan-headers
    wayland.dev
    shaderc
    soundtouch
    zstd.dev
  ];

  nativeBuildInputs = [
    cmake
    pkg-config
    extra-cmake-modules
    zip
    qt6.wrapQtAppsHook
    qt6.qtbase
  ];

  # Add Qt private headers path (qpa is only in qtbase 6.10)
  # Qt 6.11 removed qpa/qplatformnativeinterface.h
  # The old header is at /nix/store/...qtbase-6.10.2/include/QtGui/6.10.2/QtGui/qpa/
  shellHook = ''
    QPA_DIR=$(find /nix/store/ -maxdepth 1 -name 'qtbase-6.10.2' -type d 2>/dev/null | head -1)/include
    if [ -n "$QPA_DIR" ]; then
      export CFLAGS="$CFLAGS -I$QPA_DIR"
      export CXXFLAGS="$CXXFLAGS -I$QPA_DIR"
      echo "Added Qt 6.10 qpa include: $QPA_DIR"
    else
      echo "WARNING: Qt 6.10 qpa headers not found in nix store"
    fi
    echo "=== PCSX2 3D Screenshot Build Shell ==="
  '';
}
