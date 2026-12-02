{ pkgs, inputs }:
let
  wayland = pkgs.wayland.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ./ignore-unhandled-data-offer-actions.patch ];
  });
  original = inputs.septabee.packages.${pkgs.stdenv.hostPlatform.system}.default;
  oldWaylandPath = builtins.unsafeDiscardStringContext "${pkgs.wayland}/lib";
  runtimeLibraries = pkgs.lib.makeLibraryPath (with pkgs; [
    stdenv.cc.cc.lib
    libx11
    pipewire
    vulkan-loader
    wayland
    libxkbcommon
  ]);
in
original.overrideAttrs (old: {
  passthru = (old.passthru or { }) // { septabeeRuntimeLibraries = runtimeLibraries; };
  postFixup =
    if pkgs.lib.hasInfix oldWaylandPath old.postFixup then
      builtins.replaceStrings [ oldWaylandPath ] [ "${wayland}/lib" ] old.postFixup
    else
      throw "Septabee's Wayland library path changed; update the local drag-and-drop workaround";
})
