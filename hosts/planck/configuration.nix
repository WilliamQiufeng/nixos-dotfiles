{ lib, pkgs, ... }:
{
  networking.proxy.default = "http://127.0.0.1:7897";
  networking.proxy.noProxy = "localhost,127.0.0.1,::1,mirror.sjtu.edu.cn,ftp.sjtu.edu.cn";
  networking.firewall.allowedTCPPorts = [ 7897 ];
  nix.settings = {
    substituters = lib.mkForce [
      "https://mirror.sjtu.edu.cn/nix-channels/store?priority=10"
      "https://cache.nixos.org/?priority=40"
    ];
    experimental-features = [ "nix-command" "flakes" ];
    max-jobs = 2;
    cores = 2;
  };
  environment.systemPackages = [
    pkgs.git
    (pkgs.writeShellScriptBin "nrs" (builtins.readFile ./nrs))
  ];
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "before-home-manager";
    users.planck = import ./home.nix;
  };
}
