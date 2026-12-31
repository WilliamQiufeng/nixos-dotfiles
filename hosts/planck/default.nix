{ inputs }:
let
  board = ./hardware;
in
import (inputs.planckPkgs + "/nixos/lib/eval-config.nix") {
  system = "aarch64-linux";
  modules = [
    (inputs.home-manager.outPath + "/nixos")
    ./configuration.nix
    ./bootloader.nix
  ] ++ map (file: board + ("/" + file + ".nix")) [
    "desktop" "audio" "wifi" "planck-usb" "kernel4" "access" "ime"
  ];
}
