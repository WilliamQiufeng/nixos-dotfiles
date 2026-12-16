{ lib, pkgs, ... }:
let
  casaTemplate = pkgs.writeText "casa.config.toml" ''
    model_provider = "casa"

    [model_providers.casa]
    name = "Casa"
    base_url = "https://apikey.casa/v1"
    env_key = "CASA_API_KEY"
    wire_api = "responses"
  '';
in
{
  programs.zsh.enable = true;

  # Codex saves model changes in the profile. Seed it once after old links are removed.
  home.activation.seedCasaProfile = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    profile="$HOME/.codex/casa.config.toml"
    if [[ ! -e "$profile" && ! -L "$profile" ]]; then
      run ${pkgs.coreutils}/bin/install -Dm600 ${casaTemplate} "$profile"
    fi
  '';

  programs.zsh.initContent = ''
    cx() {
      local key_file="$HOME/.config/codex/casa.key" key
      if [[ -f "$key_file" ]]; then
        key=$(<"$key_file") || return 1
      else
        read -rs 'key?Casa API Key: ' || return 1
        print
        [[ -n "$key" ]] || return 1
        (umask 077; setopt noclobber; mkdir -p "''${key_file:h}" && print -r -- "$key" > "$key_file") || return 1
      fi
      CASA_API_KEY="$key" codex -p casa "$@"
    }
  '';
  programs.zsh.oh-my-zsh = {
    enable = true;
    plugins = [
      "git"
    ];
    theme = "robbyrussell";
  };
}
