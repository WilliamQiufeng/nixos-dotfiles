{ lib, pkgs, ... }:
let
  hook = pkgs.writeShellScriptBin "planck-install-efi" ''
    export PATH=${lib.makeBinPath [ pkgs.coreutils pkgs.util-linux pkgs.gnugrep ]}:/run/current-system/sw/bin
    ${builtins.readFile ./install-efi}
  '';
in {
  fileSystems."/boot/efi" = {
    device = "/dev/disk/by-uuid/504C-414E";
    fsType = "vfat";
    options = [ "umask=0077" "noexec" "nosuid" "nodev" ];
  };
  environment.systemPackages = [ hook ];
  boot.loader.generic-extlinux-compatible.enable = lib.mkForce false;
  boot.loader.external = {
    enable = true;
    installHook = "${hook}/bin/planck-install-efi";
  };
}
