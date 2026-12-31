{ pkgs, lib, ... }:
let
  k = ./prebuilt;
  version = "7.3.11";
  kernel = lib.makeOverridable (args: pkgs.runCommand "linux-planck-${version}" {
    passthru = {
      inherit version;
      modDirVersion = "7.3.11-planck4";
      features = {};
      target = "Image";
      configfile = ./planck4.config;
      config = (pkgs.linuxManualConfig { inherit version; src = k; configfile = ./planck4.config; }).config;
      isZen = false;
      kernelOlder = lib.versionOlder version;
      kernelAtLeast = lib.versionAtLeast version;
    };
  } ''
    mkdir -p $out/dtbs/qcom $out/lib
    cp ${k}/Image $out/Image
    cp ${k}/planck4.dtb $out/dtbs/qcom/sdm850-huawei-matebook-e-2019.dtb
    cp -r ${k}/modules $out/lib/modules
    cp ${./planck4.config} $out/config
  '') { kernelPatches = []; };
in {
  boot.kernelPackages = pkgs.linuxPackagesFor kernel;
  boot.initrd.kernelModules = [ "phy_qcom_qusb2" "phy_qcom_qmp_combo" "phy_qcom_qmp_usb" "llcc_qcom" "gpi" "i2c_qcom_geni" "hid_multitouch" ];
  boot.initrd.includeDefaultModules = false;
  boot.initrd.systemd.enable = true;
  boot.initrd.systemd.tpm2.enable = false;
  boot.initrd.availableKernelModules = [ "virtio_blk" "virtio_pci" "ext4" ];
  services.displayManager.autoLogin = { enable = true; user = "planck"; };
  boot.supportedFilesystems = lib.mkForce [ "ext4" "vfat" ];
}
