{ config, pkgs, lib, ... }:
{
  # SSH。密码已在 U 盘的 PLANCKNIX 分区上设置，重建镜像后需要重新执行 dual/password.sh。
  services.openssh = {
    enable = true;
    openFirewall = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = true;
    };
  };

  # Waydroid 会话自启。nixpkgs 模块只启动 waydroid-container，图形会话里还需要
  # 单独的 session 进程；waydroid session start 会前台常驻（GLib 主循环），所以用 simple。
  # 容器未就绪时它以 0 退出，不会让登录失败。
  systemd.user.services.waydroid-session = {
    description = "Waydroid session";
    after = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${config.virtualisation.waydroid.package}/bin/waydroid session start";
      Restart = "on-failure";
      RestartSec = 5;
    };
  };

  # 摄像头：CAMSS + s5k3l6xx 后置传感器 + cn3927e 音圈马达，均为 planck4 内核已有模块。
  # 设备树已启用 &camss 与 rear-camera@10；前置 gc5025 在设备树里是注释状态，未启用。
  boot.kernelModules = [ "videodev" "qcom-camss" "s5k3l6xx" "cn3927e" ];
}
