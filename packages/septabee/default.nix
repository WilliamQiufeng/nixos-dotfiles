{ pkgs, inputs }:
let
  scheduler = pkgs.runCommandCC "septabee-scheduler" { } ''
    mkdir -p "$out/lib"
    $CC -shared -fPIC -O2 -Wall ${./preserve-reset-on-fork.c} -ldl -o "$out/lib/scheduler.so"
  '';
  wayland = pkgs.wayland.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ./ignore-unhandled-data-offer-actions.patch ];
  });
  original = inputs.septabee.packages.${pkgs.stdenv.hostPlatform.system}.default;
  oldWaylandPath = builtins.unsafeDiscardStringContext "${pkgs.wayland}/lib";
in
original.overrideAttrs (old: {
  postFixup =
    if pkgs.lib.hasInfix oldWaylandPath old.postFixup && pkgs.lib.hasInfix "--set SEPTABEE_LINK_THINGY" old.postFixup then
      builtins.replaceStrings
        [ oldWaylandPath "--set SEPTABEE_LINK_THINGY" ]
        [ "${wayland}/lib" "--prefix LD_PRELOAD : ${scheduler}/lib/scheduler.so --set SEPTABEE_LINK_THINGY" ]
        old.postFixup
    else
      throw "Septabee's wrapper changed; update the local Wayland and scheduler workarounds";
})
