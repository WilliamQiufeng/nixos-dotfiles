{
  system,
  home-manager,
  inputs,
  nixpkgs,
  nix4vscode,
  pkgs-2505,
  pkgs-unstable,
  ...
}:
nixpkgs.lib.nixosSystem {
  inherit system;
  modules = [
    ./configuration.nix
    inputs.septabee.nixosModules.default
    ({ pkgs, ... }: {
      programs.septabee = {
        enable = true;
        package = import ../../packages/septabee { inherit pkgs inputs; };
      };
    })
    {
      nixpkgs.overlays = [
        nix4vscode.overlays.default
        (final: prev: {
          # The Wayback snapshot for 4.1.13.29 serves 4.1.13.26.
          wechat = prev.wechat.overrideAttrs (old: {
            src =
              if old.version == "4.1.13.29" then
                prev.fetchurl {
                  inherit (old.passthru.source.upstream) url;
                  inherit (old.passthru.source.src) hash;
                }
              else
                old.src;
          });
          qq = prev.qq.overrideAttrs (old: {
            src = prev.fetchurl {
              url = "https://github.com/libzonda/Linux-QQ-release/releases/download/3.2.27/QQ_3.2.27_260401_amd64_01.deb";
              hash = "sha256-iI5gc0VSZAzab2B+w1I/6idSD/zx45Ou+uyqSJzCC+c=";
            };
          });
        })
      ];
    }
    (
      { pkgs, lib, ... }:
      {
        nixpkgs.overlays = [
          (final: prev: {
            gnome-control-center = prev.gnome-control-center.overrideAttrs (old: {
              # Wrap the binary to always see GNOME as the desktop
              postFixup = (old.postFixup or "") + ''
                wrapProgram $out/bin/gnome-control-center \
                  --set XDG_CURRENT_DESKTOP GNOME
              '';
            });
          })
          (final: prev: {
            microsoft-edge = prev.microsoft-edge.overrideAttrs (old: (
              let
                deps = [
                  (final.libxml2.overrideAttrs rec {
                    version = "2.13.8";
                    src = final.fetchurl {
                      url = "mirror://gnome/sources/libxml2/${lib.versions.majorMinor version}/libxml2-${version}.tar.xz";
                      hash = "sha256-J3KUyzMRmrcbK8gfL0Rem8lDW4k60VuyzSsOhZoO6Eo=";
                    };
                  })
                ];
              in {
                rpath = old.rpath + ":" + lib.makeLibraryPath deps + ":" + lib.makeSearchPathOutput "lib" "lib64" deps;
                binpath = old.binpath + ":" + lib.makeBinPath deps;
              }
            ));
          })
        ];
      }
    )
    
    home-manager.nixosModules.home-manager
    {
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        users.william = import ./home.nix;
        backupFileExtension = "backup";
        extraSpecialArgs = {
          inherit inputs;
          inherit nix4vscode;
          inherit pkgs-2505;
          inherit pkgs-unstable;
        };
      };
    }
    inputs.minegrub-world-sel-theme.nixosModules.default
  ];
}
