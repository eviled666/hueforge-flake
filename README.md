# HueForge Nix Flake

A Nix flake wrapper for [HueForge](https://www.hueforge.com/), the 3D printing lithophane software.

## Important

This flake does **not** include the HueForge AppImage. HueForge is paid software - you must purchase and download it yourself from the [official website](https://www.hueforge.com/).

## Usage

1. Download your HueForge AppImage from your HueForge account
2. Run with the path to your AppImage:

```bash
HUEFORGE_APPIMAGE=/path/to/HueForge_Linux_vX.X.X.AppImage nix run --impure github:YOUR_USERNAME/hueforge#
```

Or if you've cloned the repo locally:

```bash
HUEFORGE_APPIMAGE=/path/to/HueForge.AppImage nix run --impure .#
```

## Requirements

- Nix with flakes enabled
- x86_64-linux system
- Your own HueForge AppImage (purchased separately)

## Why `--impure`?

The `--impure` flag is required because the flake reads the `HUEFORGE_APPIMAGE` environment variable at evaluation time. This allows each user to specify their own AppImage path without modifying the flake.

## License

This flake wrapper is provided as-is. HueForge itself is proprietary software owned by its respective developers.
