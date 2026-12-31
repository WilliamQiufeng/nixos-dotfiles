let
  override = builtins.getEnv "PLANCK_FIRMWARE";
  local = builtins.getEnv "HOME" + "/nixos-dotfiles/hosts/planck/firmware";
  root = if override != "" then override else if builtins.pathExists (local + "/qcom") then local else "/home/planck/nixos-dotfiles/hosts/planck/firmware";
in
builtins.path {
  path = builtins.toPath (root + "/qcom/sdm850/HUAWEI/AL09");
  name = "AL09";
  sha256 = "sha256-9I3R40x5YPGwnpyPrrnEzpZ4gEKlaLdVZuqsJBnYBGY=";
}
