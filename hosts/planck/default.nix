{ inputs }:
let
  board = ./hardware;
in
import (inputs.planckPkgs + "/nixos/lib/eval-config.nix") {
  system = "aarch64-linux";
  modules = [
    (inputs.home-manager.outPath + "/nixos")
    ./configuration.nix
    {
      # Mihomo 1.19.27 breaks the proxy list in Clash Verge (upstream #7235).
      home-manager.extraSpecialArgs.planckMihomo = inputs.nixpkgs.legacyPackages.aarch64-linux.mihomo;
    }
    ./bootloader.nix
  ] ++ map (file: board + ("/" + file + ".nix")) [
    "desktop" "audio" "wifi" "planck-usb" "kernel4" "access" "ime"
  ];
}
