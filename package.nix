{
  lib,
  buildGoModule,
  fetchgit,
  pkg-config,
  wrapGAppsHook3,
  at-spi2-core,
  glib,
  gdk-pixbuf,
  gtk3,
  gst_all_1,
  brltty,
  liblouis,
  libx11,
  libxres,
  libxtst,
  libxi,
  libxfixes,
  libxkbcommon,
  dbus,
  xclip,
  speechd,
  git,
  tesseract,
  withOcr ? true,
}:

buildGoModule (finalAttrs: {
  pname = "cthulhu";
  version = "2026.10.31";

  src = fetchgit {
    url = "https://git.stormux.org/storm/cthulhu.git";
    rev = "db6b9cc49247f27c33e3eb91241f359626ce6fc7"; # tag 2026.10.31
    hash = "sha256-a3ZqF63etkk/boR2AABdsQC2tItFaKpwtoRMeEYM8Ck=";
  };

  vendorHash = "sha256-CuGdhKCMC7HefGkWPGY6IZ8VhpTVkY9szrhmDBFD+Hg=";

  # Same three programs the upstream Arch PKGBUILD builds and installs.
  subPackages = [
    "cmd/cthulhu"
    "cmd/cthulhu-braille"
    "cmd/cthulhu-input-helper"
  ];

  # Upstream builds only cthulhu-braille with this tag; it is harmless for the
  # other two (they do not import the native BrlAPI code).
  tags = [ "brlapi" ];

  env.CGO_ENABLED = 1;

  postPatch = ''
    # Point the hard-coded liblouis table directory at the Nix store.
    substituteInPlace internal/braille/tables.go internal/braille/translate_native.go \
      --replace-fail /usr/share/liblouis/tables ${liblouis}/share/liblouis/tables
  '';

  nativeBuildInputs = [
    pkg-config
    wrapGAppsHook3
  ];

  buildInputs = [
    at-spi2-core
    glib
    gdk-pixbuf
    gtk3
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base # playbin, audiotestsrc, basic decoders
    gst_all_1.gst-plugins-good # pulsesink, more decoders
    brltty # libbrlapi
    liblouis
    libx11
    libxres
    libxtst
    libxi
    libxfixes
    libxkbcommon
    dbus
  ];

  # The upstream test suite needs a live X/AT-SPI session and spawns real
  # processes (the Arch PKGBUILD even patches a racy /proc test), so it cannot
  # run in the Nix sandbox.
  doCheck = false;

  # Helper programs Cthulhu runs by name. They go at the end of PATH so the
  # system's own copies (for example a configured speech-dispatcher) win.
  preFixup = ''
    gappsWrapperArgs+=(
      --suffix PATH : ${
        lib.makeBinPath (
          [
            xclip
            speechd
            git # Tentacle (plugin) repository discovery and updates
          ]
          ++ lib.optional withOcr tesseract
        )
      }
    )
  '';

  postInstall = ''
    install -Dm644 AUTHORS -t $out/share/doc/cthulhu
  '';

  meta = {
    description = "Desktop-agnostic screen reader with speech, Braille, and Tentacle support";
    longDescription = ''
      Cthulhu is Storm Dragon's screen reader for Linux desktops. It began as a
      fork of GNOME's Orca and has since been rewritten in Go. It speaks through
      Speech Dispatcher, reads applications over AT-SPI2 and drives Braille
      displays through BrlAPI and liblouis.
    '';
    homepage = "https://git.stormux.org/storm/cthulhu";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    mainProgram = "cthulhu";
  };
})
