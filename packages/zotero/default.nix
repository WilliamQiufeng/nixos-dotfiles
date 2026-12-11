{ pkgs }:

let
  version = "11.0-beta.10";
  build = "${version}%2Bf6c78ad89";
in
pkgs.stdenv.mkDerivation {
  pname = "zotero";
  inherit version;

  src = pkgs.fetchurl {
    url = "https://download.zotero.org/client/beta/${build}/Zotero-${build}_linux-x86_64.tar.xz";
    hash = "sha256-WVLQRvJwcoS6RbWzMhGZUzQIYs8ZmalOWSmCFaXnrKw=";
  };

  nativeBuildInputs = with pkgs; [
    autoPatchelfHook
    patchelfUnstable
    wrapGAppsHook3
  ];

  buildInputs = with pkgs; [
    alsa-lib
    dbus-glib
    gtk3
    libxtst
    stdenv.cc.cc.lib
  ];

  runtimeDependencies = with pkgs; [
    curl
    libGL
    libva.out
    pciutils
    speechd-minimal
  ];

  # Preserve the offsets used by Gecko's packed relocations.
  patchelfFlags = [ "--no-clobber-old-sections" ];
  dontStrip = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/bin" "$out/lib/zotero"
    cp -a . "$out/lib/zotero"
    ln -s ../lib/zotero/zotero "$out/bin/zotero"

    install -Dm644 zotero.desktop "$out/share/applications/zotero.desktop"
    sed -i -e 's|^Exec=.*|Exec=zotero -url %U|' -e 's|^Icon=.*|Icon=zotero|' \
      "$out/share/applications/zotero.desktop"
    for size in 32 64 128; do
      install -Dm644 "icons/icon$size.png" "$out/share/icons/hicolor/''${size}x$size/apps/zotero.png"
    done

    runHook postInstall
  '';

  meta = {
    description = "Collect, organize, cite, and share your research sources";
    homepage = "https://www.zotero.org/";
    license = pkgs.lib.licenses.agpl3Only;
    mainProgram = "zotero";
    platforms = [ "x86_64-linux" ];
  };
}
