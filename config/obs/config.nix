{ pkgs, ... }:

{
  home.file.".config/obs-studio/input-overlay-presets" = {
    source = ./input-overlay-presets;
    recursive = true;
  };

  # input-overlay folder is not created by default,
  # which would result in a crash!
  # see https://github.com/univrsal/input-overlay/issues/356
  home.file.".config/obs-studio/plugin_config/input-overlay/.keep".text = "";

  home.packages = [
    (pkgs.appimageTools.wrapType2 rec {
      pname = "yakc";
      version = "2.8.1";
      src = pkgs.fetchurl {
        url = "https://github.com/iammodev/YAKC/releases/download/v${version}/YAKC_${version}_amd64.AppImage";
        hash = "sha256-vbCkEzoJDBFA4aewOco3PGj3Oz5PZD1kct9U8m4TQ8c=";
      };
    })
  ];

  xdg.desktopEntries.yakc = {
    name = "YAKC";
    exec = "yakc";
    icon = "input-keyboard";
    terminal = false;
    categories = [ "AudioVideo" ];
  };

  # xdg.desktopEntries."com.obsproject.Studio" = {
  #   name = "OBS Studio";
  #   exec = "env QT_QPA_PLATFORM=xcb obs";
  #   icon = "com.obsproject.Studio";
  #   terminal = false;
  #   startupNotify = true;
  #   categories = [ "AudioVideo" "Recorder" ];
  #   settings.StartupWMClass = "obs";
  # };

  programs.obs-studio = {
    enable = true;
    plugins = with pkgs.obs-studio-plugins; [
      wlrobs
      obs-backgroundremoval
      obs-pipewire-audio-capture
      input-overlay
    ];
  };
}
