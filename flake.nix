{
  description = "HueForge AppImage wrapper (no binary included)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
  let
    system = "x86_64-linux";
    pkgs = import nixpkgs { inherit system; };

    pname = "hueforge";
    version = "0.9.2.3";

    # User must set this; we don't ship the AppImage
    appimagePath = builtins.getEnv "HUEFORGE_APPIMAGE";

    src =
      if appimagePath == "~/hueforge/HueForge_Linux_v0.9.2.3.AppImage" then
        throw ''
          HUEFORGE_APPIMAGE is not set.

          This flake does NOT include the HueForge AppImage (it’s a paid app).
          Download HueForge yourself, then run:

            HUEFORGE_APPIMAGE=/path/to/HueForge.AppImage nix run --impure .#
        ''
      else
        builtins.path {
          name = "HueForge-AppImage";
          path = appimagePath;
        };

    hueforge = pkgs.appimageTools.wrapType2 {
      inherit pname version src;

      extraPkgs = pkgs': with pkgs'; [
        libGL
        libGLU
        fontconfig
        freetype

        glib
        zlib

        libxkbcommon

        xorg.libX11
        xorg.libXext
        xorg.libxcb
        xorg.libXrender
        xorg.libXrandr
        xcb-util-cursor
      ];

      extraInstallCommands = ''
        mkdir -p $out/share/applications $out/share/icons/hicolor/512x512/apps

        cat > $out/share/applications/hueforge.desktop <<EOF
        [Desktop Entry]
        Type=Application
        Name=HueForge
        Exec=hueforge %U
        Icon=hueforge
        Categories=Graphics;
        EOF

        # Rename original launcher
        mv "$out/bin/${pname}" "$out/bin/.${pname}-wrapped"

        # Tiny wrapper to set env and call the real binary
        cat > "$out/bin/${pname}" <<'WRAPEOF'
        #!@bash@
        export QT_QPA_PLATFORM=xcb
        export QT_SCALE_FACTOR=1.5
        exec "$(dirname "$0")/.@pname@-wrapped" "$@"
        WRAPEOF

        substituteInPlace "$out/bin/${pname}" \
          --subst-var-by bash "${pkgs.bash}/bin/bash" \
          --subst-var-by pname "${pname}"

        chmod +x "$out/bin/${pname}"
      '';
    };
  in {
    packages.${system}.default = hueforge;

    apps.${system}.default = {
      type = "app";
      program = "${hueforge}/bin/hueforge";
    };
  };
}

