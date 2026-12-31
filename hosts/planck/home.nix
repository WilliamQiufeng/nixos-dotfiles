{ pkgs, planckMihomo, ... }:
{
  home.username = "planck";
  home.homeDirectory = "/home/planck";
  home.stateVersion = "25.11";
  programs.bash.enable = true;
  home.packages = [
    (pkgs.clash-verge-rev.override { mihomo = planckMihomo; })
  ];
  home.shellAliases = {
    enable_proxy = "export https_proxy=http://127.0.0.1:7897 http_proxy=http://127.0.0.1:7897 all_proxy=socks5://127.0.0.1:7897";
    nrt = "nrs test";
    nrb = "nrs boot";
  };
}
