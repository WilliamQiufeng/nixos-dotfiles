# MateBook PAK-AL09

启动菜单默认选择 Current，禁用内置 UFS 控制器。需要 Wi-Fi 时选择
Current - Wi-Fi，允许系统读取内置 modem 分区。Previous 用于临时启动上一代。

在 MateBook 上编辑 `~/nixos-dotfiles/hosts/planck/configuration.nix` 或
`home.nix`，然后在终端执行 `nrs`。Home Manager 随系统一起更新。
`nrs test` 临时激活，`nrs boot` 更新下次启动项，`nrs rollback` 切回上一代。
首次回滚可能回到没有 nrs 的引导系统，可通过菜单选择另一代。

EFI 安装程序仅支持当前 U 盘和固定的 planck4 内核、设备树。
改用内置存储或升级内核前需要先修改安装程序和挂载配置。

## 同步

主仓库包含硬件配置、内核、模块、设备树和音频配置。原机专用固件单独保存在
私有仓库的 planck-firmware 分支。两个仓库的 Git 对象格式不同，因此用独立检出
和 firmware.rev 固定版本。请勿强制添加 firmware 目录到公开仓库。

在已有 GitHub SSH 权限的机器上第一次安装时执行以下命令。

```bash
git clone https://github.com/WilliamQiufeng/nixos-dotfiles.git ~/nixos-dotfiles
cd ~/nixos-dotfiles
hosts/planck/sync-firmware
```

在 MateBook 上运行 `git pull --ff-only` 更新主仓库。仅在固件版本改变时需要
再次运行 `hosts/planck/sync-firmware`。新文件需先 git add，随后执行 `nrs`。
本机默认从 ~/nixos-dotfiles/hosts/planck/firmware 读取固件，其他位置可使用
PLANCK_FIRMWARE 指定绝对路径，求值时需 --impure。

## 代理

首次登录后启动 Clash Verge Rev，导入自己的配置，并确认混合端口为 7897。
系统 HTTP 和 HTTPS 代理指向 127.0.0.1 的这个端口。Bash 中可执行
`enable_proxy` 设置 SOCKS5 等小写环境变量。代理未启动时如需直接拉取公开仓库，
可使用 `git -c http.proxy= pull --ff-only`。
