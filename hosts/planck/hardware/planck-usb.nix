{ pkgs, ... }: {
  networking.hostName = "planck";
  system.stateVersion = "25.11";
  boot.loader.grub.enable = false;
  boot.loader.generic-extlinux-compatible.enable = true;
  boot.kernelParams = [ "acpi=off" "efi=novamap" "psi=1" "rootdelay=3" "module_blacklist=ufs_qcom" ];
  boot.blacklistedKernelModules = [ "ufs_qcom" ];
  boot.initrd.availableKernelModules = [ "phy_qcom_qusb2" "phy_qcom_qmp_combo" "phy_qcom_qmp_usb" "llcc_qcom" "gpi" "i2c_qcom_geni" "hid_multitouch" "usb_storage" "uas" "sd_mod" "xhci_pci" ];
  hardware.deviceTree.enable = true;
  hardware.deviceTree.name = "qcom/sdm850-huawei-matebook-e-2019.dtb";
  fileSystems."/" = { device = "/dev/disk/by-label/PLANCKNIX"; fsType = "ext4"; };
  users.users.planck = { isNormalUser = true; extraGroups = [ "wheel" "networkmanager" "audio" "video" "render" ]; };
  fonts.packages = [ pkgs.noto-fonts-cjk-sans ];
  hardware.enableRedistributableFirmware = true;
  hardware.firmware = [
    (pkgs.runCommand "planck-firmware-al09" { passthru.compressFirmware = false; } ''
      install -d "$out/lib/firmware/qcom/sdm850/HUAWEI/AL09"
      cp -a ${import ../firmware.nix}/. "$out/lib/firmware/qcom/sdm850/HUAWEI/AL09/"
    '')
  ];
  services.timesyncd.enable = true;
}
