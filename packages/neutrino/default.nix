{ pkgs }:
let
  archive = pkgs.fetchurl {
    name = "NEUTRINO-online-v3.2.5.zip";
    url = "https://downloads.studio-neutrino.com/downloads/ntrn_dc113257b5e4538b7369b87d";
    hash = "sha256-BrMyiXVqsJtnFcS7mncaAYV88jiQgzHlkQ0B8VhOQKs=";
  };
  package = pkgs.runCommand "neutrino-3.2.5" { nativeBuildInputs = [ pkgs.unzip ]; } ''
    mkdir -p "$out"
    unzip -q ${archive} -d "$out"
    chmod +x "$out/NEUTRINO/Run.sh" "$out/NEUTRINO/bin/neutrino" "$out/NEUTRINO/bin/musicXMLtoLabel"
  '';
in
pkgs.writeShellScriptBin "neutrino" ''
  data_dir="''${XDG_DATA_HOME:-$HOME/.local/share}/neutrino"
  mkdir -p "$data_dir"/score/musicxml "$data_dir"/score/label/{full,mono,timing} "$data_dir/output"
  for name in bin model settings; do
    [ -e "$data_dir/$name" ] || ln -s "${package}/NEUTRINO/$name" "$data_dir/$name"
  done
  # shortcut: Keep the editable Run.sh on upgrades; replace it manually when changing NEUTRINO versions.
  [ -e "$data_dir/Run.sh" ] || cp "${package}/NEUTRINO/Run.sh" "$data_dir/Run.sh"
  cp -n "${package}"/NEUTRINO/score/musicxml/*.musicxml "$data_dir/score/musicxml/"
  export LD_LIBRARY_PATH="/run/opengl-driver/lib:''${LD_LIBRARY_PATH:-}"
  cd "$data_dir"
  exec bash ./Run.sh "$@"
''
