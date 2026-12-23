# iris-uv 游戏环境

在 5090 的 Niri 会话中，按 `Mod+D` 搜索并启动 `Steam`。独立安装的《白银之城》国服入口名为
`Silver Palace Cn`，搜索 `Silver`
即可。两者都在 Nixpak 内运行。Steam 登录和乐元素账号登录分别在各自的客户端完成。

首次部署时，已经运行的 Niri 会话可能没有 `DISPLAY`。新登录的 Niri 会话会自动发现
`xwayland-satellite` 并按需启动。旧会话中的下载完成后再退出桌面，以免中断下载。

## 游戏数据

| 内容                 | 5090 上的路径                                          |
| -------------------- | ------------------------------------------------------ |
| Steam 库与兼容数据   | `~/Gaming/.local/share/Steam`                          |
| umu 的 Steam 运行时  | `~/Gaming/.local/share/umu`                            |
| 《白银之城》专用前缀 | `~/Gaming/Games/silver-palace-cn/prefix`               |
| 启动菜单             | `~/.local/share/applications/silver-palace-cn.desktop` |

两个沙箱把 `~/Gaming` 映射成各自的 `$HOME`，共享游戏文件。沙箱内的 `~/Games` 就是宿主机的
`~/Gaming/Games`。在国服启动器里选择专用前缀内的 C 盘安装游戏，数据会写入 NVMe 持久盘。
普通重启保留这些目录。正式清盘前请另外备份存档和未同步的游戏数据。

## 重装国服启动器

从[国内官网](https://www.silverpalace.cn/zh-cn/entrance)下载官方 PC 安装包。
在 5090 的图形会话打开终端，先确认当前版本的安装文件名。第一次运行 umu 需要下载 Valve 运行时，
有时安装窗口会延迟出现。安装协议和账号操作在游戏窗口完成。

下面以 1.2.8.2416 版的默认安装目录为例。请从包含本脚本的仓库版本执行，按需替换下载文件名。

```sh
cd ~/iris-nix
nix shell --inputs-from . nixpkgs#nushell -c nu scripts/umu-game/umu-install.nu \
  silver-palace-cn "$HOME/Downloads/SilverPalace_1.2.8_2416.exe" \
  'drive_c/Program Files/SilverPalaceLauncherCN/Launcher.exe' umu-default
```

如果安装器自动打开了客户端，脚本可能要等客户端退出后才生成菜单。已有游戏文件时，
把安装包参数换成 `-` 即可只重建入口。改过安装目录时，同时修改启动程序相对前缀的路径。
如果游戏目录内的 `conf` 设置了 `LAUNCHER`，它会覆盖脚本生成的默认路径。

打开已安装的启动器也可以运行下面的命令。请始终通过沙箱执行游戏目录里的脚本。

```sh
umu-sandbox "$HOME/Games/silver-palace-cn/run"
```

## 配置来源

沿用
[ryan4yin/nix-config 的游戏沙箱](https://github.com/ryan4yin/nix-config/tree/43ff25c795ab756587ece6133704e50ce1377355/hardening/nixpaks)
及其
[umu 安装脚本与模板](https://github.com/ryan4yin/nix-config/tree/43ff25c795ab756587ece6133704e50ce1377355/.agents/skills/nix-config-umu-game/scripts)，
见 [MIT 许可](./ryan4yin-LICENSE.txt)。本仓库将安装脚本放在 `scripts/umu-game/`。
系统和 Home Manager 的 `modules.desktop.gaming.enable` 仅在 iris-uv 开启。
Steam 和 umu 使用同一套图形、中文字体和手柄访问策略。保留 Niri 的 XWayland 按需启动机制、
直连 NVIDIA 独显和 Sunshine 串流，不额外开放 Steam 远程播放端口。
