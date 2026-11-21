{ pkgs }:
let
  archive = pkgs.fetchurl {
    name = "NEUTRINO-windows-GUI-v3.2.6.ex.zip";
    url = "https://downloads.studio-neutrino.com/downloads/ntrn_a28504eda00389a7db4c1e88";
    hash = "sha256-uEI2zd6AMVcb+0UI90gqPp6Rqvc7sQDtssByGX18hlc=";
  };
  package = pkgs.runCommand "neutrino-gui-3.2.6" { nativeBuildInputs = [ pkgs.p7zip ]; } ''
    mkdir -p "$out"
    export LC_ALL=C.UTF-8
    7z x -y -mcp=932 -o"$out" ${archive} >/dev/null
    mv "$out/windows（調声支援ツール）.v3.2.6.ex/NEUTRINO 調声支援ツール" "$out/app"
    rmdir "$out/windows（調声支援ツール）.v3.2.6.ex"
  '';
  launcher = pkgs.writeShellScriptBin "neutrino-gui" ''
  set -e
  data_dir="''${XDG_DATA_HOME:-$HOME/.local/share}/neutrino-gui"
  mkdir -p "$data_dir/app/model"
  for name in bin settings license; do
    [ -e "$data_dir/app/$name" ] || ln -s "${package}/app/$name" "$data_dir/app/$name"
  done
  [ -e "$data_dir/app/model/MERROW" ] || ln -s "${package}/app/model/MERROW" "$data_dir/app/model/MERROW"
  # shortcut: Keep projects and settings on upgrades; replace the copied editor files when changing GUI versions.
  [ -e "$data_dir/app/NEUTRINOTyouseiSienTool-v1.11.0.0" ] || cp -r "${package}/app/NEUTRINOTyouseiSienTool-v1.11.0.0" "$data_dir/app/"
  chmod -R u+w "$data_dir/app/NEUTRINOTyouseiSienTool-v1.11.0.0"
  [ -e "$data_dir/app/NEUTRINO調声支援ツール.exe" ] || cp "${package}/app/NEUTRINO調声支援ツール.exe" "$data_dir/app/"
  export WINEPREFIX="$data_dir/wine-prefix"
  if [ ! -e "$WINEPREFIX/drive_c/windows/dotnet48.installed.workaround" ]; then
    WINE="${pkgs.wineWow64Packages.stable}/bin/wine" PATH="${pkgs.wineWow64Packages.stable}/bin:$PATH" "${pkgs.winetricks}/bin/winetricks" -q dotnet48
  fi
  # Wine renders WPF popup menus black with hardware rendering.
  WINEDEBUG=-all "${pkgs.wineWow64Packages.stable}/bin/wine" reg add 'HKCU\Software\Microsoft\Avalon.Graphics' /v DisableHWAcceleration /t REG_DWORD /d 1 /f >/dev/null
  WINEDEBUG=-all "${pkgs.wineWow64Packages.stable}/bin/wine" reg add 'HKCU\Software\Wine\Fonts\Replacements' /v Arial /t REG_SZ /d 'Liberation Sans' /f >/dev/null
  for name in 'Yu Gothic UI' 'Meiryo UI' Meiryo 'MS Gothic'; do
    WINEDEBUG=-all "${pkgs.wineWow64Packages.stable}/bin/wine" reg add 'HKCU\Software\Wine\Fonts\Replacements' /v "$name" /t REG_SZ /d 'Noto Sans CJK JP' /f >/dev/null
  done
  cd "$data_dir/app"
  exec "${pkgs.wineWow64Packages.stable}/bin/wine" "NEUTRINO調声支援ツール.exe" "$@"
  '';
  desktopItem = pkgs.makeDesktopItem {
    name = "neutrino-gui";
    desktopName = "NEUTRINO Tuning Editor";
    exec = "${launcher}/bin/neutrino-gui";
    categories = [ "AudioVideo" "Audio" ];
  };
in
pkgs.symlinkJoin {
  name = "neutrino-gui";
  paths = [ launcher desktopItem ];
}
