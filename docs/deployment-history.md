# 双机部署记录

这里保留各阶段验证时的现场记录。下文的待重启、待复测等标记对应当时的状态。
接班先读[当前交接](../iris/handoff.md)，再按需要回查。

## 恢复与网络

两套公开系统均使用 `secrets/empty/` 作为默认密钥输入，验证新克隆时无需取回私库。
crimson 的 Mihomo 私有源已加密备份到独立私库，管理员和离线恢复密钥均已通过解密比对。
恢复时按 [密钥说明](../secrets/README.md) 使用带口令的身份文件，无需重新初始化。
crimson 第 46 代和 iris-uv 第 23 代均已实测 Mihomo、TUN 和联网。UV 独立运行，
已验证本机面板、DNS 和 Tailscale 路由，待重启复核。

## 首次部署与游戏

iris-uv 第 2 代冷启动已验证
RTX 5090、Niri、SSH 持久挂载与公钥登录、`/data` 和 32 GiB 交换。MT7927 已开启，未测试配对。
第 4 代 `uv-niri` 已切回 Nix 管理的 Sunshine，NVENC 探测通过。用户已确认 Moonlight 配对，
T430 可访问串流入口，切回后尚未验证实际串流。请勿从 Fuzzel 另启 Sunshine，以免绕过 Nix 配置。
第 5 代已启用 [Nixpak 游戏环境](./gaming.md)，Steam 和《白银之城》国服启动器窗口已验证。
首次部署的旧会话临时使用 XWayland，重新登录后由 Niri 接管。游戏本体尚未实测。
第 6 代已启用桌面共用的 `bluetui`，已验证终端命令和蓝牙供电状态。

## 桌面与登录

crimson 第 47 代和 iris-uv 第 7 代共用 Niri 工作区、Waybar 和 iwd，恢复步骤见
[Git 指南](./git.md)。
两台已核对桌面链接和服务。iris-uv 的有线 DHCP、DNS 和 SSH 已验证，未测试无线关联。
T430 第 48 代已改名为 `iris-crimson`，私库收件人仍为 `crimson`。iris-uv 已切到第 8 代。
两台共用 Gruvbox 文字控制台色板和棱镜 tuigreet 登录页，保留手动登录与底部快捷键。
T430 第 55 代和 iris-uv 第 15 代已执行 `boot`，待重启验证。新配置取消 TTY5 专用控制台。
greetd 会话等系统启动完成后清屏，在 TTY1 显示登录页。等待 10 秒超时也能登录，TTY2 备用。
未设置 `useTextGreeter` 或启动状态过滤，见[登录恢复](./git.md#恢复桌面登录)。
iris-crimson 第 53 代（6.18.67）和 iris-uv 第 14 代（7.3.8）已执行 `switch`，保留原有桌面。
两面同色的米色棱镜已部署，iris-uv 待重启复核。
两台均由 Home Manager 安装[单行应用启动器](../home/linux/gui/base/iris-launcher/)。
`Mod+D` 覆盖 Waybar，仅接入应用搜索和启动，两台的开关测试均通过。Fuzzel 保留给电源菜单。
两台共用 [qutebrowser 主题和快捷键](../home/linux/gui/base/browsers.nix)，书签和会话各自保留。

2026-12-26，iris-uv 从第 24 代切换到第 25 代。Home Manager 激活成功，
已验证[微信和 QQ](../iris/handoff.md#uv-的微信和-qq)的正式入口和 Qt 登录变量。
保留第 22 代启动的桌面会话。Niri、Mihomo、greetd 和 llama-swap 持续运行，
系统和用户均无失败单元。Qt 外观待重新登录后验证。

同日，UV 从第 25 代启动后已核对 Qt 会话变量。UV 切换到第 26 代，T430 切换到第 61 代。
两台的 Home Manager 都已激活，系统和用户均无失败单元。
[Zathura 配置](../iris/handoff.md#两台的-zathura)指向同一份 Nix Store 文件。
在 UV 的隔离 Wayland 会话用临时 PDF 验证了新窗口隐藏标题栏并保留状态栏。

同日，UV 第 27 代和 T430 第 62 代改用 [Dunst](../iris/handoff.md#两台的桌面通知)。
已验证两台的通知接口均由 Dunst 1.13.2 接管，测试通知发送成功。UV 的隔离 Wayland 会话
另行验证了中文、Gruvbox 配色、进度条和三种优先级的默认显示时长。

同日，UV 第 28 代和 T430 第 63 代启用 [Qt 的 Gruvbox 主题](../iris/handoff.md#两台的-qt-主题)。
两台均通过新登录脚本离屏验证 Qt 5 和 Qt 6 的 Kvantum 控件，保留 Fcitx5 插件路径。
切换时保留了原有 Niri 会话，待重新登录后核对桌面应用。

## 音乐与播放队列

T430 第 57 代和 iris-uv 第 18 代已启用 [MPD、mpc 和 ncmpcpp](../home/linux/gui/base/media.nix)。
两台均已核对 Dotfiles 原件并用临时音频验证 `8` 键显示频谱。空格暂停，未改为线形波形。
iris-uv 已核对 MPD 持久挂载和 Home Manager 的启动顺序，待冷启动复核。
本地播放使用带频谱的原版 ncmpcpp。网易云使用 [Musicfox](../home/linux/gui/base/go-musicfox/)
和 mpv，默认 Gruvbox 主题。保留独立播放队列，避免 Musicfox 初始化时清空本地 MPD。

## 本机推理与语音

iris-uv 第 21 代已启用普通用户 Podman、NVIDIA CDI 和本机
[Basalt 推理](./reference-differences.md#本机推理)。
iris-uv 第 22 代已切换，已核对 zswap 使用 Zstd，压缩池上限为物理内存的 10%。
[Niri 显存池规则](../hosts/iris-uv/hardware-nvidia.nix)已安装，保留原会话，待重新登录后复测显存。
`qwen4` 已启用 1M 上下文和默认思考，入口为 `http://127.0.0.1:63081/v1`。
UV 的 [VoxCPM2](./reference-differences.md#本机语音合成)
已验证参考音合成和按行流式输出。[Qwen3-ASR-1.7B](./reference-differences.md#本机语音识别)
已验证 GPU 和 CPU 转写。听说交替时可用
[共享语音进程](./reference-differences.md#共享语音进程)
`iris-voice --iris`，先预热语音再加载 Qwen4。联合入口已验证 7 轮短对话。
[百万输入联测](./reference-differences.md#1m-连续对话)使用两个独立语音进程。
历史由临时测试程序传入。主机冷启动、麦克风、扬声器和长期记忆待验证。
重装前按[恢复步骤](./git.md#恢复-uv-本机推理)另存 SSD 上的模型与构建目录。

## 硬件与固件

T430 第 54 代已完成一次性诊断。Nouveau 从 ACPI 取得有效 VBIOS，探测下一段时仍报错。
greetd、Niri 和 DP-2 正常。临时配置已移除，见
[iris-crimson 设备档案](../iris/iris-crimson.md)。
iris-uv 第 12 代已启动修补版 7.3.8，MSFT8000 注册错误消失，两个 ITE8853 均保留。
已识别 5090、蓝牙与无线网卡，USB-C 外设待实测。BIOS 升至 2604 后已重新识别 RDSEED。
硬件、固件、风扇设置和网络唤醒进度见 [iris-uv 设备档案](../iris/iris-uv.md)。
更新内核会停用版本限定的补丁，复查步骤和两套仓库的差异见[参考仓库对照](./reference-differences.md)。
两盘不加密，重启按清单保留个人文件，正式重装重置两盘。T430 统一管理各节点的权限方案待定。

## 终端与阅读

iris-crimson 第 60 代和 iris-uv 第 24 代已启用 Eza、Bat、Dust、Lazygit、Zathura、
[Newsboat 和 NeoMutt](../home/base/tui/reading.nix)。订阅和账号由各机自行维护，未登录邮箱。
UV 的阅读进度、订阅、账号和 Lazygit 状态已挂载到持久盘，待冷启动复核。
