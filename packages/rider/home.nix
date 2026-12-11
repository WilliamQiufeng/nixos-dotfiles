{ pkgs, lib, ... }:

let
  dotnetSdk = pkgs.dotnetCorePackages.combinePackages [
    pkgs.dotnet-sdk_10
    pkgs.dotnetCorePackages.sdk_8_0
  ];

  extra-path = with pkgs; [
    dotnetSdk
    dotnetCorePackages.sdk_6_0
    dotnetPackages.Nuget
    mono
    msbuild
    # Add any extra binaries you want accessible to Rider here
  ];

  extra-lib = with pkgs; [
    stdenv.cc.cc.lib
    zlib
    icu
    openssl
    xorg.libX11
    xorg.libXi
    xorg.libXext
    xorg.libXrandr
    xorg.libXcursor
    glib
    SDL2
    libGL
    libglvnd
    alsa-lib
    libpulseaudio
    libdecor
    wayland
  ];

  opengl-driver-lib = "/run/opengl-driver/lib:/run/opengl-driver-32/lib";
  riderVmOptions = pkgs.writeText "rider64.vmoptions" ''
    -Dawt.toolkit.name=WLToolkit
  '';

  rider = pkgs.rider.overrideAttrs (attrs: {
    postInstall = ''
      # Wrap rider with extra tools and libraries
      mv $out/bin/rider $out/bin/.rider-toolless
      makeWrapper $out/bin/.rider-toolless $out/bin/rider \
        --argv0 rider \
        --set-default RIDER_VM_OPTIONS "${riderVmOptions}" \
        --prefix PATH : "${lib.makeBinPath extra-path}" \
        --set DOTNET_ROOT "${dotnetSdk}/share/dotnet" \
        --set DOTNET_ROOT_X64 "${dotnetSdk}/share/dotnet" \
        --set DOTNET_HOST_PATH "${dotnetSdk}/share/dotnet/dotnet" \
        --set DOTNET_MULTILEVEL_LOOKUP "0" \
        --prefix NIX_LD_LIBRARY_PATH : "${lib.makeLibraryPath extra-lib}:${opengl-driver-lib}" \
        --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath extra-lib}:${opengl-driver-lib}"
    ''
    + attrs.postInstall or "";
  });
in
{
  home.packages = with pkgs; [

    # .NET Development

    dotnetSdk
    mono
    rider
  ];
}
