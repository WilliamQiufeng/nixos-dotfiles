{ pkgs, ... }:
{
  networking.proxy.default = "http://127.0.0.1:7897";
  networking.proxy.noProxy = "localhost,127.0.0.1,::1";
  networking.firewall.allowedTCPPorts = [ 7897 ];
  nix.settings = {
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
