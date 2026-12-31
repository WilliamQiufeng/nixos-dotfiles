{ pkgs, ... }:
let
  wlan = pkgs.runCommand "planck-wlanmdsp" {
    passthru.compressFirmware = false;
    nativeBuildInputs = [ pkgs.zstd ];
  } ''
    dir="$out/lib/firmware/qcom/sdm850/HUAWEI/AL09"
    mkdir -p "$dir"
    zstd -d ${pkgs.compressFirmwareZstd pkgs.linux-firmware}/lib/firmware/ath10k/WCN3990/hw1.0/wlanmdsp.mbn.zst -o "$dir/wlanmdsp.mbn"
  '';
  common = {
    wantedBy = [ "multi-user.target" ];
    unitConfig.ConditionKernelCommandLine = "planck.wifi=1";
    serviceConfig = {
      Restart = "on-failure";
      RestartSec = 8;
      RestartPreventExitStatus = 78;
    };
  };
in {
  hardware.firmware = [ wlan ];
  hardware.wirelessRegulatoryDatabase = true;
  services.udev.extraRules = ''
    SUBSYSTEM=="block", KERNEL=="ufro*", ENV{UDISKS_IGNORE}="1", ENV{SYSTEMD_READY}="0", MODE="0600", GROUP="root"
  '';
  systemd.services.planck-tftp = common // {
    path = [ pkgs.kmod ];
    script = ''
      for mod in qrtr qrtr_smd rmtfs_mem qcom_pd_mapper; do modprobe "$mod"; done
      exec ${pkgs.tqftpserv}/bin/tqftpserv
    '';
  };
  systemd.services.planck-rmtfs = common // {
    after = [ "planck-tftp.service" ];
    wants = [ "planck-tftp.service" ];
    path = [ pkgs.kmod pkgs.rmtfs pkgs.gnused pkgs.coreutils ];
    script = ''
      modprobe qcom_q6v5_mss
      modprobe ath10k_snoc
    '' + builtins.readFile ./modem.sh;
  };
}
