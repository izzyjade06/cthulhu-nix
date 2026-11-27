# Cthulhu for Nix

A Nix flake that packages Cthulhu, Storm Dragon's screen reader for Linux
desktops. Cthulhu started as a fork of GNOME's Orca and has since been
rewritten in Go. It talks through Speech Dispatcher, reads applications over
AT-SPI2, and drives Braille displays through BrlAPI and liblouis. Wine Access
uses it.

Packaged version: tag 2026.10.31 (commit db6b9cc49247f27c33e3eb91241f359626ce6fc7).
The build follows upstream's Arch PKGBUILD (distro-packages/Arch-Linux/cthulhu):
it builds and installs cthulhu, cthulhu-braille and cthulhu-input-helper.

## Outputs

- packages.x86_64-linux.default and packages.x86_64-linux.cthulhu
- overlays.default, which adds pkgs.cthulhu

## Using it in a NixOS configuration

Add the flake as an input in your flake.nix:

    inputs.cthulhu.url = "path:/path/to/nix-packages/cthulhu";
    inputs.cthulhu.inputs.nixpkgs.follows = "nixpkgs";

Then in a NixOS module:

    nixpkgs.overlays = [ inputs.cthulhu.overlays.default ];
    environment.systemPackages = [ pkgs.cthulhu ];

    # Cthulhu needs these at run time.
    services.gnome.at-spi2-core.enable = true; # AT-SPI accessibility bus
    services.speechd.enable = true;            # Speech Dispatcher
    # Optional, for Braille displays:
    # services.brltty.enable = true;

To build without OCR support (drops tesseract from the wrapper), override it:
pkgs.cthulhu.override { withOcr = false; }.

To try it without installing: nix run .#default

## Notes

- xclip, speech-dispatcher, git and tesseract are added to the end of the
  program's PATH, so the system's own copies win when they exist.
- The liblouis table directory, which upstream hard-codes as
  /usr/share/liblouis/tables, is patched to point at the Nix store.
- Wine Access is a separate package. Cthulhu finds its helper through the
  CTHULHU_WINE_ACCESS_HELPER variable, ~/.local/libexec/wine-access/, or
  wine-access.exe on PATH (the /usr/libexec paths do not exist on NixOS).
- The upstream test suite is not run, because it needs a live X and AT-SPI
  session.

## Upstream and licence

Upstream: https://git.stormux.org/storm/cthulhu

Cthulhu is licensed under the GNU General Public License, version 3 or later.
The Nix files in this repository are offered under the same licence.

## Binary cache

Built on GitHub Actions and cached at `https://izzyjade06.cachix.org`
(public key `izzyjade06.cachix.org-1:QCYakBAHrBRL1i913Bg63UVR6xHHNCiE7bRpf90ep+g=`).

The packaging files are MIT licensed (LICENSE); the packaged software keeps its upstream licence.

*These Nix packaging files were written with help from Claude (Anthropic's AI assistant) and tested by the repository owner.*
