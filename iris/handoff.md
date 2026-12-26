# 从 UV 接手 I.R.I.S

2026-12-26 在两台机器上核对。**先看当前主机和工作树，再决定在哪台修改。**
本次交接把 Crimson 上的配置和项目记录带到 UV，不迁移聊天记录、登录状态或模型文件。
旧的核心选型笔记写于模型安装之前，不能用来判断当前进度。

## 开始工作

按 `Mod+Shift+Return` 打开 Foot，运行 `iris-desk` 进入 Herdr 的 `iris-nix` 会话。若缺少 Codex 面板，
先按 `Ctrl+B`，再按 `Alt+C`。只用 Codex 时也可以在 `~/iris-nix` 里直接运行 `codex`。
两种入口选一个即可。先读[仓库指南](../AGENTS.md)，再核对以下信息。

```sh
cd ~/iris-nix
git status -sb
git diff --stat
git diff --cached --stat
hostname
git log -1 --oneline --decorate
readlink /nix/var/nix/profiles/system
readlink -f /run/current-system
readlink -f /run/booted-system
```

| 主机                              | Flake 输出     | 本次开机 | 当前已切换 | 主要用途                              |
| --------------------------------- | -------------- | -------- | ---------- | ------------------------------------- |
| [iris-uv](./iris-uv.md)           | `uv-niri`      | 第 25 代 | 第 32 代   | 本地 Codex、编译、RTX 5090 推理和串流 |
| [iris-crimson](./iris-crimson.md) | `crimson-niri` | 第 55 代 | 第 67 代   | 移动维护、核对结果和远程访问          |

两边的 `~/iris-nix` 各有工作树。切换机器前先核对 `origin/master`，同一批改动只在一台上写。
提交、推送或启用系统配置要按当次授权执行。拉取前注意 Niri 和 Waybar 的链接，
详见[双机交接](../docs/git.md#双机交接)。构建放在 UV，自动远程构建尚未接通。

2026-12-26 在 UV 将此前未跟踪的 16 个文件纳入本地提交 `e3235ac`。干净克隆中三台主机和
UV 安装器均通过离线求值，UV 桌面输出与第 32 代一致。另机同步前核对远端提交号及本地改动。
**UV 重启前先保存 qutebrowser 数据和需要的 Shell 历史**，详见[核查与修复](./TODO.md#nixos-核查与修复)。

## 已经能用什么

- UV 已核对 `codex`、`herdr`、`iris-desk` 和 Codex 登录状态。`~/iris-nix` 与 `~/.codex`
  分别挂载在持久盘上。GitHub 写权限与 Codex 登录分开验证。
- 2026-12-26，UV 用临时密钥签名虚构数据，生成 Nix 文件缓存并通过 SSH 写入绿联 NAS。
  T430 直接从 NAS 取回三个文件，核对摘要后用临时公钥验签，再离线导入空的 Nix Store。
  测试时 UV 在线，NAS 临时目录已清理。持久缓存、自动上传和 UV 离线验证见[存储与构建](./TODO.md#存储与构建)。
- 同日只读核对绿联 DXP4800 Plus 的 KVM 和 libvirt。4 TB 单盘留给 I.R.I.S，缺少物理冗余。
  [iris-infrared](../nixos-installer/infrared/README.md) 在 UV 的临时 KVM 中用官方 NixOS 26.11
  Minimal ISO 完成安装。取下数据盘后 SSH 可用，缓存停用。重新挂载已有数据盘后，
  `--install` 拒绝覆盖。换空系统盘，用配置归档和 `--reuse-data` 恢复后可读回测试文件。
  [第 4 卷读错误](#nas-第-4-卷读错误)后改用第 3 卷。已完成[临时验证](#nas-第-3-卷临时验证)
  和 [libvirt 过渡部署](#nas-第-3-卷过渡部署)。
- 两台共用 Niri、Waybar、qutebrowser、MPD、ncmpcpp、Musicfox 和终端工具。
  Bash 和 Fish 都能用 Eza 和 Lazygit 的缩写。Newsboat 的订阅和 NeoMutt 的账号由各机维护。
  UV 独立运行 Mihomo，SSH 和 Tailscale 可用。订阅与密钥按[密钥说明](../secrets/README.md)管理。
- UV 上的 `llama-swap.service` 已运行。本机入口 `http://127.0.0.1:63081/v1/models`
  能列出 `qwen4`。Qwen4-35B-A3B NVFP4 使用 Basalt，保留 1,048,576 token 上限与默认思考。
  [百万输入联测](../docs/reference-differences.md#1m-连续对话)用的是临时实例和合成录音。
  约 0.9 秒的开口时间仅对应接近上限的四次热机追问，缓存失效后整段重读约需 70 秒。
- Qwen3-ASR-1.7B 和 VoxCPM2 分别由 `iris-hear`、`iris-say` 调用，`iris-voice --iris`
  可共用语音进程。重装前另存 `~/models`、`~/src`、`~/.local/bin` 和用户服务，
  包括私人参考音。仅克隆 Git 仓库无法恢复这些内容。参见[推理恢复](../docs/git.md#恢复-uv-本机推理)。

### UV 的微信和 QQ

2026-12-26 仅在 [UV 用户入口](../home/hosts/linux/iris-uv.nix) 启用
`modules.desktop.messaging.enable`，沿用[参考仓库的 Nixpak 封装](https://github.com/ryan4yin/nix-config/tree/125673aece230cbaeb400c7271e6481e9e5ad1b5/hardening/nixpaks)。
第 25 代已切换，Home Manager 激活成功。移除第 24 代的四个临时链接后，已验证
`Mod+D` 搜索“微信”或“QQ”使用 `/etc/profiles/per-user/$USER/share/applications/`
下的正式入口。未登录客户端，保留 `~/.var/app/` 下的应用数据。

第 25 代通过 `nixos-rebuild switch --store-path` 激活临时副本的构建结果。
`home/linux/gui/base/misc.nix` 和 `hardening/nixpaks/` 下的 `wechat.nix`、`qq.nix`、
`modules/wechat-policy.nix` 已随 `e3235ac` 纳入 Git。

### 两台的 Qt 主题

两台共用[桌面工具模块](../home/linux/gui/base/desktop-tools.nix)的 `Gruvbox-Dark-Brown` 主题。
Home Manager 为 Qt 5 和 Qt 6 安装 Kvantum 插件，保留 Fcitx5 插件路径。
切换后重新登录 Niri，再用 `printenv QT_STYLE_OVERRIDE QT_PLUGIN_PATH` 核对。
第一项应为 `kvantum`，第二项应包含 Fcitx5 和两代 Qt 的插件目录。应用自绘界面可能保留原配色。

仅 UV 额外启用 `modules.desktop.qt.enable`，沿用
[参考仓库的 Qt 设置](https://github.com/ryan4yin/nix-config/blob/125673aece230cbaeb400c7271e6481e9e5ad1b5/home/linux/gui/base/desktop-tools.nix#L10-L20)。
已核对 `QT_QPA_PLATFORMTHEME=xdgdesktopportal` 和 `QT_WAYLAND_DISABLE_WINDOWDECORATION=1`。

### 两台的 Zathura

两台的 [zathurarc](../home/linux/gui/base/zathurarc) 已同步 `set window-decoration false`。
新窗口隐藏顶部标题栏，保留 Gruvbox 配色和底部状态栏，按 `b` 可切换状态栏。
切换前已打开的窗口需重新打开。

### 两台的桌面通知

[Dunst](../home/linux/gui/base/dunst.nix) 已替换 Mako。Home Manager 管理配置和 D-Bus 入口，
无需在 Niri 里重复自启。沿用
[Dotfiles 的通知布局和时长](https://github.com/GeniusLazzyKing/Dotfiles/blob/4859225b21d0e70cf9279519ae724dd78c28c532/.config/dunst/dunstrc)，
低优先级和普通通知默认显示 7 秒和 12 秒，紧急通知用 Gruvbox 黄框，默认常驻。

### 两台的 Foot

[Foot 模块](../home/linux/gui/base/foot.nix) 合并了
[Dotfiles 的主配置、快捷键和配色](https://github.com/GeniusLazzyKing/Dotfiles/tree/4859225b21d0e70cf9279519ae724dd78c28c532/.config/foot)。
登录 Niri 后，Home Manager 配置的 `foot.service` 自动启动。Foot、系统登录和 SSH 使用 Bash。
[Kitty](../home/base/gui/terminal/kitty.nix) 默认启动 Fish，启用 vi 键位。
[快捷键](../home/linux/gui/niri/conf/keybindings.kdl) 由 Niri 直接执行。

- `Mod+Return` 在当前工作区显示或隐藏居中的个人 Kitty。隐藏后保留同一个 Shell，
  退出最后一个 Shell 会关闭浮层。多屏时浮层固定在首次打开的屏幕。
- `Mod+Shift+Return` 每次通过 `footclient -N -o csd.size=0` 在 `1terminal`
  新开一个无标题栏的 Bash 窗口。
  需要 Herdr 工位时，在窗口里运行 `iris-desk`。
- `Mod+D` 搜索 Foot，通过服务另开普通窗口。命令 `foot` 仍可独立运行。

2026-12-26 在 UV 构建两套系统，UV 切到第 32 代，T430 切到第 67 代。
两台均通过 `foot --check-config`。Foot 的 `[csd]` 中设置 `size=0` 隐藏标题栏。
服务只在启动时读取配置，快捷键和启动器也显式传入该设置。重启服务会关闭它管理的全部窗口。

修改 `kitty.nix` 并切换系统后，在 Kitty 里按 `Ctrl+Shift+F5` 重载配置，
或在该窗口里运行 `kill -USR1 "$KITTY_PID"`。按 `Ctrl+Shift+F6` 查看配置。
已有 Shell 会继续运行。浮层行列数和内边距由 `keybindings.kdl` 指定，改动后先保存工作，
退出浮层内的所有 Shell，再按 `Mod+Return` 重建。

[Starship 模块](../home/base/core/starship.nix) 保留 Bash 的 `~/.config/starship.toml` 和 `◈`。
Fish 使用 `~/.config/fish/starship.toml`，与
[Dotfiles 的配置](https://github.com/GeniusLazzyKing/Dotfiles/blob/4859225b21d0e70cf9279519ae724dd78c28c532/.config/fish/starship.toml)
一致。插入、普通、可视、替换单字符和连续替换模式分别显示 `[I]`、`[N]`、`[V]`、`[r]`、`[R]`。
命令失败后显示 `[E]`。从 Fish 进入 Bash 时恢复 `◈`，退出后回到 Fish。

## NAS 第 4 卷读错误

2026-12-26，UV 上的 `result-infrared/SHA256SUMS` 全部通过。向 NAS 的 `/volume4/IRIS`
传输官方 ISO 后，回读校验在约 214 MiB 处长时间停顿。已终止校验，确认临时文件和本次创建的
空子目录均已清理。保留原共享目录，未迁移任何用户的个人文件夹。

当时第 4 卷仅有一块 4 TB 硬盘（`sdc`），第 3 卷和当前账号的个人目录位于另一块盘（`sdd`）。
SMART 总评 `PASSED`，属性 5、197、198 的原始值分别为 548、270、272。
对应设备的内核日志有 11 条读 I/O 错误。先确认异机备份，在 UGOS 存储管理中重新核对实际盘位。
卷号和设备名不能用于推断插槽。不要将用户目录迁至异常卷。

恢复时先在健康存储上核对权限和 ISO 摘要。上传期间临时子目录和文件的 Linux 权限从
`700/600` 变成 `777/777`，需单独检查 UGOS 共享权限。实测 `vnet-bridge1` 指向联网的
`eth1`，`vnet-bridge0` 指向未联网的 `eth0`。保留 NAS 管理口设置，建机后验证 VirtIO
块设备、独立地址和 UV 到客户机的连通性。

## NAS 其他存储卷

2026-12-26 只读核对了已挂载卷、SMART 属性、历史短测和本次开机的内核日志。
下表的三项原始值依次为重映射扇区、待处理扇区、离线不可纠正扇区。第 4 卷沿用上次结果。

| 存储卷  | 当时的硬盘型号 |   可用空间 | SMART 5 / 197 / 198 | 最近两次短测或实测 |
| ------- | -------------- | ---------: | ------------------- | ------------------ |
| 第 1 卷 | WD5000AVDS     |  394.8 GiB | 514 / 6 / 0         | 两次短测读取失败   |
| 第 2 卷 | WD20EFPX       | 1409.1 GiB | 0 / 0 / 0           | 两次短测通过       |
| 第 3 卷 | WD20EARX       |  825.9 GiB | 6 / 13 / 3          | 两次短测读取失败   |
| 第 4 卷 | WD4000FYYZ     |     未复测 | 548 / 270 / 272     | ISO 回读停顿       |

四个卷各只有一块成员盘，均无镜像冗余。119 GiB 的 NVMe 承载 UGOS 系统。
表中容量为迁移前的快照。用户随后在 UGOS 将个人文件夹统一迁至第 2 卷。仅核对了当前账号，
`/home/<账号>` 与 `/volume2/@home/<账号>` 指向同一目录，全部文件可读，有迁移前摘要的文件均匹配。
独立临时副本尚不完整。不要为部署虚拟机切换个人文件夹的全局存放位置。

## NAS 第 3 卷临时验证

2026-12-26 在 DXP4800 Plus 的第 3 卷复核 WD20EARX。测试前后 SMART 5、197、198 均为 6、12、3。
期间设备的 `ioerr_cnt` 增长，内核日志未发现新增块设备读写错误。
此前短测两次失败，验证通过不能排除介质故障。
私有临时目录中的 4 MiB 样本、官方 ISO 和离线安装介质均通过直接回读校验。
使用非特权 QEMU 进程和 KVM，分配 2 vCPU、4 GiB 内存及 64 GiB、200 GiB 两块稀疏虚拟盘。
通过 UEFI 启动官方 ISO，从第二张只读介质运行仓库的 `install.sh`。
全盘空白检查和系统镜像回读校验通过。
弹出两张光盘后成功从系统盘启动，客户机 `iris-infrared` 挂载了 `/dev/vdb` 上的 `iris-data`。

UV 用临时密钥签名普通 Nix 构建产物，经 QEMU Guest Agent 以客户机普通账号写入 `/data/nix-cache`。
SSH 转发连接被重置。改用 QEMU 临时端口映射后，隔离网络缺少回程路由，在客户机内为测试地址补上
临时主机路由。UV 和 T430 分别通过 NAS 局域网地址从 Nginx 取包到空 Store，内容比对通过。
两台机器均验证了缺少公钥时验签失败、指定临时公钥后通过，HTTP PUT 返回 403，未开放路径返回 404。

已移除端口映射并关闭客户机。两块虚拟盘的 `qemu-img check` 均通过，测试目录已清理。
没有修改 NAS 管理口、网桥或账号组。下方常驻实例不依赖此次临时端口和路由。

## NAS 第 3 卷过渡部署

2026-12-26 暂时无法换盘，按用户选择在第 3 卷部署 `iris-infrared`。使用
[系统 libvirt](../nixos-installer/infrared/README.md#用-libvirt-管理)
管理，保留 UGOS 的存储池和网络。
目录为 `/volume3/iris-infrared`。2 vCPU、4 GiB 内存、UEFI、64 GiB 系统盘和 200 GiB 数据盘。
两块 qcow2 都在同一块 WD20EARX 上。SMART 5、197、198 为 6、12、3，保留此前读错记录。
只存放可重建的系统和缓存，私钥、重要文件及唯一备份不能放在此卷。换盘前重新核实实际盘位。

使用 UV 上已校验的 `result-infrared/` 恢复包。临时安装实例无网卡，在官方 ISO 中执行
`install.sh`。两盘全零检查、系统盘回读和两盘的 `qemu-img check` 通过。保留 UV 原包，
安装光盘和临时目录已清理。常驻实例通过 `vnet-bridge1` 接入 `eth1`，DHCP 分配局域网地址。
已验证客户机关机后再次启动，系统盘扩容、`/data`、Nginx 和 SSH 正常，已设置 libvirt 自启。
本次没有重启 NAS。下次 NAS 开机后核对卷挂载、网络就绪和虚拟机自启顺序。

UV 与 T430 各自保管管理密钥，公钥授权给同一个 `zzy` 账号。首次本地密码由用户在私有串口
控制台设置，已恢复默认控制台。SSH 禁止密码登录。客户机数据盘上的 `/data/nix-cache`
通过 TCP 8100 提供只读 HTTP 服务。管理账号可以写缓存，长期发布身份、签名和客户端信任另行配置。

两台均用各自密钥登录，验证了 sudo 权限和主机公钥。UV 通过 SSH 发布临时签名的虚构包，
两台分别从客户机 HTTP 端口取回到空 Store。无公钥时验签失败，指定临时公钥后通过，文件内容一致。
HTTP PUT 返回 403。验收后已清理样本，两台均确认缓存入口可读且样本返回 404。
UV 的 `result-infrared-libvirt/domain.xml` 保存了实际虚拟机定义，已核对 SHA-256。
定义文件不含虚拟盘、NVRAM 和密钥。换盘前另存恢复包和需要保留的状态。

## 接着做什么

1. 先听用户这次的目标。没有继续上轮测试的授权时，保留运行中的模型、桌面与网络。
   需要优化大脑时，先看缓存复用、首句耗时及显存和内存占用，保留 1M、默认思考和回答质量。
   语音模型优化暂缓，优先保证中文自然度。
2. 下次计划内重启后检查 UV 的持久挂载、Mihomo、推理入口和桌面。检查 Niri 显存时区分登录后
   的初始占用与长时间使用后的占用。两台最近一次切换都还没有同代冷启动记录。
3. 真实麦克风、扬声器、全双工、长期记忆和专用 Agent 还没有完成。
   动手前读[设计约定](./README.md)和[待办清单](./TODO.md)。不要给她预设性格或称呼。
   对话历史由测试程序传入，长上下文不能代替长期记忆。
