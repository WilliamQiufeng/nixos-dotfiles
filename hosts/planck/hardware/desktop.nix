# Planck 4 用户空间设置。
{ pkgs, ... }:
{
  nixpkgs.hostPlatform = "aarch64-linux";
  networking.networkmanager.enable = true;
  networking.nftables.enable = true;
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  hardware.graphics.enable = true;
  hardware.bluetooth.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };
  services.pipewire.wireplumber.extraConfig = {
    "91-planck-speaker"."monitor.alsa.rules" = [
      {
        matches = [ { "node.name" = "alsa_output.platform-sound.HiFi__Speaker__sink"; } ];
        actions.update-props = { "audio.format" = "S16LE"; "audio.rate" = 48000; };
      }
    ];
    "92-planck-headphone"."monitor.alsa.rules" = [
      {
        matches = [ { "node.name" = "alsa_output.platform-sound.HiFi__Headphone__sink"; } ];
        actions.update-props = { "audio.format" = "S16LE"; "audio.rate" = 48000; };
      }
    ];
  };
  virtualisation.waydroid.enable = true;
  environment.systemPackages = with pkgs; [
    alsa-utils bluez iw v4l-utils
  ];
}
