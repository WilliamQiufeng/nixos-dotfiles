{
  description = "NixOS configuration";

  inputs = {
    planckPkgs = {
      url = "github:NixOS/nixpkgs/3d46470bb3030020f7e1361f33514854f5bfa86d";
      flake = false;
    };
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs_2505.url = "github:nixos/nixpkgs/nixos-25.05";
    nixpkgs_unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    septabee = {
      url = "github:WilliamQiufeng/septabee-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix4vscode = {
      url = "github:nix-community/nix4vscode";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    minegrub-world-sel-theme = {
      url = "github:Lxtharia/minegrub-world-sel-theme";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      nixpkgs,
      nixpkgs_2505,
      nixpkgs_unstable,
      home-manager,
      nix4vscode,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs-2505 = import nixpkgs_2505 {
        inherit system;
        config.allowUnfree = true;
      };
      pkgs-unstable = import nixpkgs_unstable {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      nixosConfigurations = {
        planck = import ./hosts/planck { inherit inputs; };
        william = import ./hosts/william {
          inherit system;
          inherit home-manager;
          inherit inputs;
          inherit nixpkgs;
          inherit nix4vscode;
          inherit pkgs-2505;
          inherit pkgs-unstable;
        };
      };
    };
}
