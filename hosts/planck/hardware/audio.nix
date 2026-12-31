{ pkgs, ... }:
let
  ucm = pkgs.runCommand "planck-ucm" {} ''
    mkdir -p "$out"
    cp -r ${pkgs.alsa-ucm-conf}/share/alsa/ucm2/. "$out/"
    chmod -R u+w "$out"
    cp -r ${./ucm-planck}/Qualcomm/sdm850 "$out/Qualcomm/"
    cp -r ${./ucm-planck}/conf.d/sdm845/. "$out/conf.d/sdm845/"
    for codec in wcd934x wsa881x; do
      cp -r "${./ucm-planck}/codecs/$codec/." "$out/codecs/$codec/"
    done
    test -s "$out/Qualcomm/sdm850/HiFi.conf"
    test -s "$out/codecs/wcd934x/init.conf"
  '';
in {
  environment.sessionVariables.ALSA_CONFIG_UCM2 = "${ucm}";
  systemd.user.services.wireplumber.environment.ALSA_CONFIG_UCM2 = "${ucm}";
  systemd.user.services.pipewire.environment.ALSA_CONFIG_UCM2 = "${ucm}";
}
