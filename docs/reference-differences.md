# I.R.I.S 与参考仓库的配置差异

本次核对以
[ryan4yin/nix-config 的 `43ff25c`](https://github.com/ryan4yin/nix-config/tree/43ff25c795ab756587ece6133704e50ce1377355)
为基准，时间为 2026-12-23。I.R.I.S 一侧包含单行应用启动器、登录页、TTY 分离与
5090 的 ACPI 改动。实际运行的代数和冷启动结果见[交接记录](../AGENTS.md)。

- [内核与主板](#内核与主板) 说明选版原因、补丁边界和撤销条件。
- [部署与恢复](#部署与恢复)、[网络与密钥](#网络与密钥)、[登录与桌面](#登录与桌面)、[游戏与串流](#游戏与串流)
  对照实际行为。
- [文件清单](#文件清单) 收录本次对照的全部文件，按差异类型折叠，方便按路径查找。

## 内核与主板

参考仓库的
[idols-ai](https://github.com/ryan4yin/nix-config/blob/43ff25c795ab756587ece6133704e50ce1377355/hosts/idols-ai/hardware-configuration.nix#L41)
和
[idols-aquamarine](https://github.com/ryan4yin/nix-config/blob/43ff25c795ab756587ece6133704e50ce1377355/hosts/idols-aquamarine/hardware-configuration.nix#L24)
都显式选择 `pkgs.linuxPackages_latest`。两边的版本号由各自的 `flake.lock` 决定。
参考仓库的
[nixpkgs 锁定版本](https://github.com/NixOS/nixpkgs/blob/c555305170f8bdcc9d420912c04cdf3d6d61d08c/pkgs/os-specific/linux/kernel/kernels-org.json)
对应 7.3.7，[I.R.I.S 的锁定版本](https://github.com/NixOS/nixpkgs/blob/a349d4b3ce421fa2a68b233bf13609665ebf0884/pkgs/os-specific/linux/kernel/kernels-org.json)
对应 7.3.8。这里比较能构建的版本，未连接参考作者的机器。

| 内核       | 本仓库可选版本                 | 选择依据                                                                                |
| ---------- | ------------------------------ | --------------------------------------------------------------------------------------- |
| 默认 LTS   | 6.18.67                        | T430 使用默认分支。维护周期长。6.18.67 的 MT7925 PCI 驱动表缺少 5090 所需的 MT7927 ID。 |
| 最新稳定版 | 7.3.8                          | 5090 选择此分支，保留 MT7927 支持和同一套 NVIDIA 模块。                                 |
| 测试版     | 7.4-rc6                        | 用来验证新功能或回归。未发现本次 ACPI 修复，没在两台机器上试装。                        |
| Zen        | 7.3.8-zen1                     | 侧重桌面交互和额外补丁，本次问题没有换用它的依据。                                      |
| XanMod     | 6.18.67 或 7.3.8，后缀 xanmod1 | 额外的调度和性能调优。没有在本机测量帧率或延迟。                                        |

查阅
[内核发布分支](https://www.kernel.org/category/releases.html)、[Zen FAQ](https://github.com/zen-kernel/zen-kernel/wiki/FAQ)
和 [XanMod](https://xanmod.org/)。在表中各版、6.1.194、6.6.164、6.12.121 和检查时的 Linux 主线中，
`drivers/acpi/scan.c` 与 `drivers/i2c/i2c-core-acpi.c` 均未见针对 `MSFT8000` 的显式处理。
只做了源码核对，其他路径可能存在等效修复。可对照 MT7925 驱动的
[6.18.67](https://github.com/gregkh/linux/blob/v6.18.67/drivers/net/wireless/mediatek/mt76/mt7925/pci.c)
与
[7.3.8](https://github.com/gregkh/linux/blob/v7.3.8/drivers/net/wireless/mediatek/mt76/mt7925/pci.c)。

### 5090 的 I²C 报错

- 现象为 `Failed to register i2c client MSFT8000:00 at 0x4e (-16)`。分离 TTY 前后各两次均出现，
  `-16` 表示资源忙。X870E HERO 的 ACPI 同时列出 RHPX、U4RH 和两个 ITE8853 节点，
  与上游描述的重复注册现象相符。尚未据此判定 USB-C 端口的可用性。
- [参考桌面主机](https://github.com/ryan4yin/nix-config/blob/43ff25c795ab756587ece6133704e50ce1377355/hosts/idols-ai/default.nix#L116-L122)
  的 `hardware.i2c.enable` 供 ddcutil 通过 DDC/CI 调显示器。其 USB 设备兼容参数与本问题无关。
  参考仓库没有为这个 ID 打补丁，也没有下调控制台日志级别。
- [iris-uv 桌面入口](../hosts/iris-uv/default.nix) 通过 `boot.kernelPatches` 回移
  [Edward Blair 的 ACPI 补丁 v3 1/2](https://lists.openwall.net/linux-kernel/2026/08/29/483)
  的设备 ID。内核保留 ACPI 代理节点，跳过把代理当成独立串行总线设备的步骤。
  匹配的是该机器上的全部 `MSFT8000` 节点，包括
  `:01`。没有禁用 I²C、引入该系列的 USB-C 驱动或过滤错误日志。
- 只在 5090 桌面选择 7.3.8 时应用。首次需要编译内核和 NVIDIA 模块。换版本后补丁自动停用，
  更新锁文件时要复查。上游合入并完成冷启动验证后，删除本地补丁和版本条件。
  T430 和安装器的基础配置不依赖这项修改。

第 12 代已启动。默认启动项加载的内核与构建产物逐字节一致。本次启动日志没有上述注册错误，
两个 ITE8853 节点都在。NVIDIA 620.85.02 识别出 RTX 5090，蓝牙和 Wi-Fi 固件已加载，
系统出现 `hci0` 和 `phy0`。本次未实测 USB-C 外设、配对或无线联网。

**重启验收**。比较 `readlink -f /run/booted-system` 和 `readlink -f /run/current-system`，
同为 7.3.8 时仅看 `uname -r` 无法区分。用
`journalctl -k -b -g 'MSFT8000|ITE8853|Failed to register i2c'`
核对本次日志，尤其是地址 `0x4e`。再看 `/sys/bus/i2c/devices/` 中的 ITE8853，实测 USB-C 外设、
显示、蓝牙与 Wi-Fi。若有回归，在 systemd-boot 选择修补前的第 11 代（保留期间）。

### 5090 主机的 RDSEED 提示

I.R.I.S 的 9950X 属于 AMD Zen 5。参考桌面 ai 使用 Intel 处理器。第 12 代启动时，X870E HERO
仍为 BIOS 0606，CPU 微码为 `0x0b404023`，Linux 已隐藏 RDSEED 的 CPUID 标记。
这条提示与 I²C 补丁独立。依据
[AMD 公告 AMD-SB-7055](https://www.amd.com/en/resources/product-security/bulletin/amd-sb-7055.html)，
Ryzen 9000 桌面处理器需要包含修复的主板固件。请核对
[华硕对应型号 BIOS](https://rog.asus.com/us/motherboards/rog-crosshair/rog-crosshair-x870e-hero/helpdesk_bios/)
的 AGESA 和回退条件。NixOS 回滚无法恢复 BIOS。随后升级到 2604，微码变为
`0x0b40403b`，Linux 重新报告 RDSEED。详见 [iris-uv 设备档案](../iris/iris-uv.md)。

## 部署与恢复

| 范围       | 参考仓库                                                                     | I.R.I.S 与保留原因                                                                                                                                                                              |
| ---------- | ---------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 入口与平台 | 支持多台 Linux、Darwin、虚拟机和服务器，有跨架构输出、测试、覆盖包与部署工具 | [outputs](../outputs/x86_64-linux/src/) 只组装两台 x86_64 Niri 桌面。保留 haumea、`mylib`、`myvars` 和 Home Manager 的主机导入方式。                                                            |
| 主机       | `idols-ai` 为 Intel 与 RTX 4090，另有 AMD、笔记本等配置                      | [iris-uv](../hosts/iris-uv/) 为 AMD X870E 与 RTX 5090，输出 `uv-niri`。[iris-crimson](../hosts/iris-crimson/) 为 T430，输出 `crimson-niri`，保留 Intel 视频解码和独显外接口的控制台映射。       |
| 板载无线   | 参考主机没有本板的蓝牙固件提取模块                                           | [hardware-bluetooth.nix](../hosts/iris-uv/hardware-bluetooth.nix) 从锁定的华硕包提取并校验蓝牙固件。linux-firmware 补齐且冷启动通过后移除。它与 ACPI 补丁独立。                                 |
| 启动       | systemd-boot 公共超时默认 8 秒，ai 有 Secure Boot、休眠和专用电源策略        | [core.nix](../modules/nixos/base/core.nix) 默认 5 秒，保留 10 个配置。T430 独立启用电源配置守护进程，未照搬 ai 的密钥和休眠策略。                                                               |
| 磁盘       | ai 使用 LUKS、Btrfs 与临时根，另有备份与监控配置                             | [5090 磁盘](../hosts/iris-uv/disko-fs.nix) 为两块未加密盘，含临时根、Btrfs、32 GiB 交换文件与 `/data`。[持久化](../hosts/iris-uv/preservation.nix) 按本机目录指定。重启保留和重装备份分开处理。 |
| 安装       | 轻量安装 Flake 与主系统分开，按主机执行分区、挂载和安装                      | [离线安装器](../nixos-installer/README.md) 复用 UV 基础模块，增加 ISO、Python 安装程序、只读预检和测试。正式安装会重置两块盘。                                                                  |
| 部署与缓存 | Justfile 的 `niri` 默认 switch，还支持集群部署和局域网缓存                   | 本地 [Justfile](../Justfile) 主要管理 Mihomo，构建和 switch 单独执行。默认关闭局域网缓存，使用公共源。未接入参考作者的内网、监控、备份或 CI。                                                   |

## 网络与密钥

| 范围           | 参考仓库                                                              | I.R.I.S 与保留原因                                                                                                                                                                             |
| -------------- | --------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 接入           | ai 关闭 NetworkManager，使用 systemd-networkd 管理固定 IPv4 和 DHCPv6 | 两台桌面用 [iwd 与 impala](../modules/nixos/desktop/networking/wireless.nix)，地址交给 DHCP。安装后的文本系统仍有 NetworkManager。                                                             |
| 防火墙         | 公共模块使用 nftables 和参考内网的规则                                | [本地规则](../modules/nixos/base/networking/firewall.nix) 启用 Tailscale，信任 `tailscale0`，放行其 UDP 端口。没有复制对方的子网和监控例外。                                                   |
| 账号与 SSH     | 公共模块集中管理用户、授权公钥和 SSH 限制                             | 公共模块保留本机用户、wheel 和 Kitty 终端支持。UV 在 [base.nix](../hosts/iris-uv/base.nix) 禁用密码及键盘交互式 SSH 登录，使用持久化的主机与用户资料。T430 对所有节点的权限方案仍待定。        |
| Mihomo         | ai 开启原生核心与本地面板，还有主机专用网络处理                       | [模块、生成器、策略和示例](../modules/nixos/desktop/networking/mihomo/) 四个文件与参考一致。仅 T430 的系统输出开启该模块，启用 resolved 集成。UV 未开启。                                      |
| 服务密钥       | agenix 模块按桌面、服务器等角色列出密文，另有 Darwin 配置             | [secrets/nixos.nix](../secrets/nixos.nix) 仍用 agenix 解密，只为桌面导入普通 `.age` 文件，CLI 选用 Rust 实现 ragenix。UV 从持久盘取得主机身份。                                                |
| 私有输入与恢复 | 参考仓库对接自己的私库和密钥角色                                      | 公共 Flake 默认使用 `secrets/empty/`。服务密文按需从独立私库取用，Mihomo 源另用 age 备份，在用户目录恢复并生成，不进入 Nix store。I.R.I.S 增加了[恢复、换钥工具和测试](../secrets/README.md)。 |

## 登录与桌面

参考仓库的
[desktop.nix](https://github.com/ryan4yin/nix-config/blob/43ff25c795ab756587ece6133704e50ce1377355/modules/nixos/desktop.nix#L42-L56)
和[本地入口](../modules/nixos/desktop.nix) 均让 greetd 执行
`tuigreet --time --cmd $HOME/.wayland-session`。
用户手动登录，Home Manager 提供的脚本启动 `niri-session`。两边都由 PAM 在登录时解锁密钥环、
修改密码时同步更新。两边都未设置 `useTextGreeter`。

I.R.I.S 额外通过 `--config` 加载 Nix 生成的 TOML。两台使用同一个 Gruvbox 控制台色板，
通过主机名区分设备。tuigreet 0.11.2 在欢迎区渲染实心棱镜和 I.R.I.S，边框和底色相同。
棱镜两面都取自壁纸的米色 `#ebdbb2`。
字符画沿用 [Waybar 图标](../home/linux/gui/waybar/conf/assets/iris-prism.svg)的轮廓，
直接在文字控制台渲染，无需启动图形会话或读取用户壁纸。

**控制台分开**。参考仓库没有这项分离。I.R.I.S 在桌面角色增加 `console=tty5`，
并屏蔽 TTY5 的 getty 和 autovt，避免 systemd 状态覆盖 TTY1 登录页。TTY2 仍可文字登录。
5090 已在第 11 代确认系统控制台为 TTY5、活动终端为 TTY1。早期内核输出仍可能短暂可见。
快捷键与恢复步骤见 [Git 指南](git.md#恢复桌面登录)。

| 范围         | 参考仓库                                                 | I.R.I.S 与保留原因                                                                                                                                                                                                   |
| ------------ | -------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 桌面组件     | Niri 调用 Noctalia，包含额外的剪贴板同步和主机定制       | [Niri](../home/linux/gui/niri/) 启动 Waybar 和 awww，Fuzzel 供电源菜单使用，保留 Mako 软件包。KDL 用仓库外链，每台单独链接显示器文件，壁纸文件需另行恢复。                                                           |
| 工作区       | ai 按屏幕脚本重排，包含 `5utility`，部分程序默认最大化   | [窗口规则](../home/linux/gui/niri/conf/windowrules.kdl) 统一 1 终端、2 浏览器、3 通讯、4 娱乐、0 其他。取消默认最大化，间隔和聚焦框均为 2。网络、蓝牙在当前工作区浮动，Steam 好友浮动，数字 Steam 游戏 ID 默认全屏。 |
| 状态栏       | Noctalia 的面板与主机配置                                | [Waybar](../home/linux/gui/waybar/) 采用 Mechabar 模块和 Gruvbox 色板。左侧工作区与标题，居中音量、网络、蓝牙、棱镜、时钟、麦克风，右侧媒体、托盘、电源。两台同款，均不显示电池。                                    |
| 输入与终端   | Fcitx5、Rime 和小鹤方案，另有语音输入和跨平台 Kitty 配置 | [微软双拼](../home/base/gui/rime/)、美式键盘、Maple Mono NF CN 和 Gruvbox Kitty。`Mod+Return` 启动 Kitty，`Mod+D` 打开[单行应用启动器](../home/linux/gui/base/iris-launcher/)。                                      |
| 日常应用     | 多款 Nixpak 浏览器、沙箱媒体程序、桌面工具和音效预设     | [用户软件](../home/linux/gui/base/) 选 qutebrowser、imv、mpv、MPD 与 ncmpcpp。保留 PipeWire、蓝牙开机供电和 bluetui。输出设备及音量由会话选择。                                                                      |
| 命令行与协作 | 公共编辑器选 Helix，另有 Pi、集群管理、扩展技能和自动化  | 默认编辑器为 Neovim。[工位](../home/base/tui/agents/packages.nix) 由 Herdr 管理 Codex、OpenCode 和 agy，保留 OpenCode V2 的命令映射。`iris-desk` 进入本仓库会话。                                                    |

[参考快捷键](https://github.com/ryan4yin/nix-config/blob/43ff25c795ab756587ece6133704e50ce1377355/home/linux/gui/niri/conf/keybindings.kdl)
调用 Noctalia 的启动面板。I.R.I.S 使用 GTK Layer Shell，打开时在屏幕顶边覆盖 Waybar，
复用状态栏的棱镜、箭头和色板。GIO 只启动可见桌面条目，排除系统服务管理的 Sunshine。
两台都由 Home Manager 安装 `iris-launcher`，Niri 的 `Mod+D` 直接调用它。
启动器不常驻，关闭后露出原栏。Fuzzel 继续为电源菜单提供选择列表。

## 游戏与串流

- 仅 UV 的[系统入口](../outputs/x86_64-linux/src/iris-uv.nix)和[用户入口](../home/hosts/linux/iris-uv.nix)
  同时打开游戏支持。保留 32 位图形库、手柄规则、DW-Proton、MangoHud 和 XWayland Satellite。
  参考桌面还提供 Heroic、Gamescope 和额外的内核与音频调优，本地没有引入这些配置。
- [Steam 和 umu](../hardening/nixpaks/) 以及六个共享沙箱模块逐字相同，入口只选择所需包。
  参考仓库在 `.agents/skills/nix-config-umu-game/scripts/` 下维护安装工具。这里移到
  [scripts/umu-game/](../scripts/umu-game/)，公共脚本与三个模板相同，安装脚本修改了示例路径和帮助文字。
  没有引入参考仓库的卸载脚本。国服《白银之城》的前缀、菜单和恢复见[游戏指南](gaming.md)。
  安装包、账号和游戏数据不随仓库分发。
- [远程桌面模块](../modules/nixos/desktop/networking/remote-desktop.nix) 与参考配置的选项一致，
  差别在注释。两台安装 Moonlight，只有 5090 启用 Sunshine，使用 wlr 捕获、仅本机管理、
  局域网和外网加密。与 ai 一样，等待 Niri 输出，码率上限为 20000
  Kbps，NVENC 使用预设 3 和全分辨率双遍。
  [UV 显卡模块](../hosts/iris-uv/hardware-nvidia.nix) 为 Sunshine 补充驱动库路径，
  待软件包能直接发现 CUDA 后移除。没有复制 ai 的 Niri 显存池限制。

## 文件清单

下表按相对路径对照参考提交的公开归档和本地 `git ls-files` 对应的工作树。比较文件字节与可执行标记，
不跟踪重命名。移动文件会分别列入两侧独有项。注释、翻译和格式变化也记为改动。
清单排除本文件、忽略文件、构建产物与私库。参考侧保留其他主机、图片、文档、测试和工具的路径，
便于确认哪些内容没有引入。

| 位置              | 同路径有改动 | 仅 I.R.I.S | 仅参考仓库 | 完全相同 |
| ----------------- | -----------: | ---------: | ---------: | -------: |
| `.agents`         |            0 |          0 |         15 |        0 |
| `.codex`          |            0 |          0 |          1 |        0 |
| `.github`         |            0 |          0 |          3 |        0 |
| `_img`            |            0 |          0 |         18 |        0 |
| `agents`          |            0 |          0 |         64 |        0 |
| `certs`           |            0 |          0 |          7 |        0 |
| `docs`            |            0 |          4 |          8 |        0 |
| `hardening`       |            1 |          0 |         62 |        8 |
| `home`            |           23 |         31 |        101 |        8 |
| `hosts`           |            0 |         13 |        159 |        0 |
| `infra`           |            0 |          0 |         13 |        0 |
| `iris`            |            0 |          1 |          0 |        0 |
| `lib`             |            2 |          0 |          9 |        0 |
| `modules`         |           16 |          1 |         56 |        7 |
| `nixos-installer` |            4 |          4 |          2 |        0 |
| `outputs`         |            2 |          2 |        133 |        0 |
| `overlays`        |            0 |          0 |          3 |        0 |
| `scripts`         |            0 |          5 |          5 |        0 |
| `secrets`         |            3 |          5 |          1 |        0 |
| `templates`       |            0 |          0 |          2 |        0 |
| `tests`           |            0 |          0 |          3 |        0 |
| `vars`            |            1 |          0 |          3 |        0 |
| `根目录`          |            8 |          0 |          5 |        0 |
| 合计              |           60 |         66 |        673 |       23 |

<details>
<summary>同路径有改动（60 个文件）</summary>

```text
.gitignore
.prettierignore
.prettierrc.yaml
.typos.toml
AGENTS.md
Justfile
flake.lock
flake.nix
hardening/nixpaks/default.nix
home/base/core/btop.nix
home/base/core/starship.nix
home/base/gui/rime/README.md
home/base/gui/rime/default.nix
home/base/gui/terminal/kitty.nix
home/base/home.nix
home/base/tui/agents/packages.nix
home/linux/base/shell.nix
home/linux/core.nix
home/linux/gui.nix
home/linux/gui/base/browsers.nix
home/linux/gui/base/desktop-tools.nix
home/linux/gui/base/fcitx5/README.md
home/linux/gui/base/fcitx5/default.nix
home/linux/gui/base/fcitx5/profile
home/linux/gui/base/gaming.nix
home/linux/gui/base/media.nix
home/linux/gui/niri/conf/config.kdl
home/linux/gui/niri/conf/keybindings.kdl
home/linux/gui/niri/conf/spawn-at-startup.kdl
home/linux/gui/niri/conf/windowrules.kdl
home/linux/gui/niri/default.nix
home/linux/tui.nix
lib/default.nix
lib/nixosSystem.nix
modules/base/fonts.nix
modules/base/nix.nix
modules/base/packages.nix
modules/nixos/base/core.nix
modules/nixos/base/default.nix
modules/nixos/base/i18n.nix
modules/nixos/base/networking/firewall.nix
modules/nixos/base/ssh.nix
modules/nixos/base/user-group.nix
modules/nixos/desktop.nix
modules/nixos/desktop/default.nix
modules/nixos/desktop/gaming.nix
modules/nixos/desktop/networking/mihomo/README.md
modules/nixos/desktop/networking/remote-desktop.nix
modules/nixos/desktop/peripherals.nix
modules/nixos/desktop/security.nix
nixos-installer/Justfile
nixos-installer/README.md
nixos-installer/configuration.nix
nixos-installer/flake.nix
outputs/default.nix
outputs/x86_64-linux/default.nix
secrets/Justfile
secrets/README.md
secrets/nixos.nix
vars/default.nix
```

</details>

<details>
<summary>仅 I.R.I.S（66 个文件）</summary>

```text
docs/gaming.md
docs/git.md
docs/nix-notes.md
docs/ryan4yin-LICENSE.txt
home/base/core/fastfetch.nix
home/base/gui/rime/default.custom.yaml
home/base/gui/rime/double_pinyin_mspy.custom.yaml
home/hosts/linux/iris-crimson.nix
home/hosts/linux/iris-uv.nix
home/linux/gui/base/iris-launcher/default.nix
home/linux/gui/base/iris-launcher/launcher.py
home/linux/gui/base/iris-launcher/style.css
home/linux/gui/waybar/LICENSE
home/linux/gui/waybar/conf/assets/iris-prism.svg
home/linux/gui/waybar/conf/assets/left-cap.svg
home/linux/gui/waybar/conf/assets/left-notch.svg
home/linux/gui/waybar/conf/assets/title-cap.svg
home/linux/gui/waybar/conf/config.jsonc
home/linux/gui/waybar/conf/modules/bluetooth.jsonc
home/linux/gui/waybar/conf/modules/clock.jsonc
home/linux/gui/waybar/conf/modules/custom/distro.jsonc
home/linux/gui/waybar/conf/modules/custom/dividers.jsonc
home/linux/gui/waybar/conf/modules/custom/power.jsonc
home/linux/gui/waybar/conf/modules/mpris.jsonc
home/linux/gui/waybar/conf/modules/network.jsonc
home/linux/gui/waybar/conf/modules/optional/tray.jsonc
home/linux/gui/waybar/conf/modules/pulseaudio.jsonc
home/linux/gui/waybar/conf/modules/window.jsonc
home/linux/gui/waybar/conf/modules/workspaces.jsonc
home/linux/gui/waybar/conf/scripts/network
home/linux/gui/waybar/conf/scripts/power
home/linux/gui/waybar/conf/style.css
home/linux/gui/waybar/conf/themes/gruvbox-dark.css
home/linux/gui/waybar/default.nix
home/linux/gui/waybar/input-keyboard-symbolic.svg
hosts/iris-crimson/default.nix
hosts/iris-crimson/hardware-configuration.nix
hosts/iris-crimson/hardware-intel-igpu.nix
hosts/iris-crimson/hardware-nvidia.nix
hosts/iris-crimson/niri-hardware.kdl
hosts/iris-uv/base.nix
hosts/iris-uv/default.nix
hosts/iris-uv/disko-fs.nix
hosts/iris-uv/hardware-bluetooth.nix
hosts/iris-uv/hardware-configuration.nix
hosts/iris-uv/hardware-nvidia.nix
hosts/iris-uv/niri-hardware.kdl
hosts/iris-uv/preservation.nix
iris/iris-uv.md
modules/nixos/desktop/networking/wireless.nix
nixos-installer/flake.lock
nixos-installer/install.py
nixos-installer/iso.nix
nixos-installer/test_install.py
outputs/x86_64-linux/src/iris-crimson.nix
outputs/x86_64-linux/src/iris-uv.nix
scripts/umu-game/common.nu
scripts/umu-game/templates/exec.sh.tpl
scripts/umu-game/templates/launcher.desktop.tpl
scripts/umu-game/templates/run.sh.tpl
scripts/umu-game/umu-install.nu
secrets/default.nix
secrets/empty/.gitkeep
secrets/manage.py
secrets/package.nix
secrets/test_manage.py
```

</details>

<details>
<summary>仅参考仓库（673 个文件）</summary>

```text
.agents/skills/nix-config-debug/SKILL.md
.agents/skills/nix-config-desktop/SKILL.md
.agents/skills/nix-config-new-host/SKILL.md
.agents/skills/nix-config-secrets/SKILL.md
.agents/skills/nix-config-umu-game/SKILL.md
.agents/skills/nix-config-umu-game/scripts/common.nu
.agents/skills/nix-config-umu-game/scripts/templates/exec.sh.tpl
.agents/skills/nix-config-umu-game/scripts/templates/launcher.desktop.tpl
.agents/skills/nix-config-umu-game/scripts/templates/run.sh.tpl
.agents/skills/nix-config-umu-game/scripts/tests/test_install.py
.agents/skills/nix-config-umu-game/scripts/umu-install.nu
.agents/skills/nix-config-umu-game/scripts/umu-uninstall.nu
.agents/skills/nix-config-update/SKILL.md
.agents/skills/nixpkgs-patched/SKILL.md
.agents/skills/nixpkgs-review/SKILL.md
.codex/config.toml
.envrc
.github/FUNDING.yml
.github/workflows/flake_evaltests.yml
.github/workflows/mirror_to_gitee.yml
LICENSE
README.md
_img/12kingdoms-1.webp
_img/12kingdoms-Youko-Rakushun.webp
_img/2023-06-17_nix-distributed-building-log.webp
_img/2023-06-17_nix-distributed-building.webp
_img/2023-08-16_nixos-riscv-cluster.webp
_img/2026-10-02_niri-noctalia_desktop.webp
_img/2026-10-06_btop-monitoring-system-info.webp
_img/idols-ai.webp
_img/idols-family.webp
_img/myself.jpg
_img/old/2023-07-13_astronvim_00-39.webp
_img/old/2024-02-18_k8s-nodes-overview.webp
_img/old/2024-03-07_orangepi5_suzu.webp
_img/old/2024-03-07_orangepi5plus_rakushun.webp
_img/old/2026-01-04_niri-noctalia_nvim.webp
_img/old/2026-01-04_niri-noctalia_overview.webp
_img/old/2026-01-05_niri-noctalia_desktop.webp
_img/rolling_girls.webp
agents/README.md
agents/evals/concurrency/README.md
agents/evals/concurrency/grade.py
agents/evals/concurrency/runs/2026-10-11.md
agents/evals/concurrency/runtime.py
agents/evals/concurrency/test_concurrency.py
agents/evals/failure-log.md
agents/evals/git-delivery/README.md
agents/evals/git-delivery/fixtures.json
agents/evals/git-delivery/runs/2026-10-10.md
agents/evals/global-rules.md
agents/evals/review-comments-and-docs/.gitignore
agents/evals/review-comments-and-docs/README.md
agents/evals/review-comments-and-docs/SCORING.md
agents/evals/review-comments-and-docs/fixtures.json
agents/evals/review-comments-and-docs/fixtures/F01-undervolt.md
agents/evals/review-comments-and-docs/fixtures/F02-run-log.md
agents/evals/review-comments-and-docs/fixtures/F02-stability-notes.md
agents/evals/review-comments-and-docs/fixtures/F03-boot-attempt.md
agents/evals/review-comments-and-docs/fixtures/F03-log-index.md
agents/evals/review-comments-and-docs/fixtures/F04-sample-log.md
agents/evals/review-comments-and-docs/fixtures/F04-soak-summary.md
agents/evals/review-comments-and-docs/fixtures/F05-applied-record.md
agents/evals/review-comments-and-docs/fixtures/F05-capture.py
agents/evals/review-comments-and-docs/fixtures/F06-storage-config.md
agents/evals/review-comments-and-docs/fixtures/F07-storage-config.md
agents/evals/review-comments-and-docs/fixtures/F07b-reference.md
agents/evals/review-comments-and-docs/fixtures/F08-worker-notes.md
agents/evals/review-comments-and-docs/fixtures/F09-queue-runbook.md
agents/evals/review-comments-and-docs/fixtures/F10-bios-readback.md
agents/evals/review-comments-and-docs/fixtures/F10-readback-notes.md
agents/evals/review-comments-and-docs/fixtures/F11-INCIDENTS.md
agents/evals/review-comments-and-docs/fixtures/F12-ratelimit.py
agents/evals/review-comments-and-docs/fixtures/F12b-contract.py
agents/evals/review-comments-and-docs/fixtures/F13-sampler.py
agents/evals/review-comments-and-docs/fixtures/F14-spec.md
agents/evals/review-comments-and-docs/fixtures/F14-throttle.py
agents/evals/review-comments-and-docs/fixtures/F14-upstream-88.md
agents/evals/review-comments-and-docs/fixtures/F15-cache.py
agents/evals/review-comments-and-docs/fixtures/F15-callers.md
agents/evals/review-comments-and-docs/fixtures/F15-state.py
agents/evals/review-comments-and-docs/fixtures/F16-source-notes.md
agents/evals/review-comments-and-docs/fixtures/F17-ops-note.md
agents/evals/review-comments-and-docs/fixtures/F18-bench-note.md
agents/evals/review-comments-and-docs/fixtures/F19-thermal-notes.md
agents/evals/review-comments-and-docs/fixtures/F19-trials.md
agents/evals/review-comments-and-docs/fixtures/docs/restore.md
agents/evals/review-comments-and-docs/fixtures/docs/storage-map.md
agents/evals/review-comments-and-docs/runs/2026-10-11-report.md
agents/evals/rule-language/README.md
agents/evals/rule-language/arms/baseline/RULE.md
agents/evals/rule-language/arms/current/RULE.md
agents/evals/rule-language/fixtures/en-doc/README.md
agents/evals/rule-language/fixtures/zh-doc/README.md
agents/evals/rule-language/grade.py
agents/evals/rule-language/runs/2026-10-11-samples.json
agents/evals/rule-language/runs/2026-10-11.md
agents/global-rules.md
agents/install-tooling.md
agents/skills/README.md
agents/skills/find-docs/SKILL.md
agents/skills/git-delivery/SKILL.md
agents/skills/git-delivery/examples.md
agents/skills/review-comments-and-docs/SKILL.md
certs/.gitignore
certs/README.md
certs/ecc-ca.crt
certs/ecc-ca.srl
certs/ecc-csr.conf
certs/ecc-server.crt
certs/gen-certs.sh
docs/BACKUP.md
docs/README.md
docs/SECURITY.md
docs/WORKAROUNDS.md
docs/bios.md
docs/nixos-modernization-options.md
docs/security-keys.md
docs/wake-on-lan.md
hardening/README.md
hardening/apparmor/default.nix
hardening/kernel-hardening.nix
hardening/nixpaks/bambu-studio.nix
hardening/nixpaks/blender.nix
hardening/nixpaks/brave-origin.nix
hardening/nixpaks/chromium.nix
hardening/nixpaks/firefox.nix
hardening/nixpaks/foliate.nix
hardening/nixpaks/google-chrome.nix
hardening/nixpaks/heroic.nix
hardening/nixpaks/imv.nix
hardening/nixpaks/krita.nix
hardening/nixpaks/microsoft-edge.nix
hardening/nixpaks/modules/blender-policy.nix
hardening/nixpaks/modules/browser-permissions.nix
hardening/nixpaks/modules/chromium-browser.nix
hardening/nixpaks/modules/fido-bwrap.nix
hardening/nixpaks/modules/file-viewer-policy.nix
hardening/nixpaks/modules/image-viewer-policy.nix
hardening/nixpaks/modules/mpv-policy.nix
hardening/nixpaks/modules/musescore-policy.nix
hardening/nixpaks/modules/obs-policy.nix
hardening/nixpaks/modules/remote-desktop-policy.nix
hardening/nixpaks/modules/slicer-policy.nix
hardening/nixpaks/modules/wechat-policy.nix
hardening/nixpaks/modules/zoom-policy.nix
hardening/nixpaks/mpv.nix
hardening/nixpaks/musescore.nix
hardening/nixpaks/obs-studio.nix
hardening/nixpaks/orca-slicer.nix
hardening/nixpaks/qq.nix
hardening/nixpaks/remmina.nix
hardening/nixpaks/telegram-desktop.nix
hardening/nixpaks/wechat.nix
hardening/nixpaks/zoom.nix
hardening/tests/policy-lib.nix
hardening/tests/policy.nix
hardening/tests/policy/bambu-studio.nix
hardening/tests/policy/blender.nix
hardening/tests/policy/brave-origin.nix
hardening/tests/policy/chromium.nix
hardening/tests/policy/firefox.nix
hardening/tests/policy/foliate.nix
hardening/tests/policy/google-chrome.nix
hardening/tests/policy/heroic.nix
hardening/tests/policy/imv.nix
hardening/tests/policy/krita.nix
hardening/tests/policy/microsoft-edge.nix
hardening/tests/policy/mpv.nix
hardening/tests/policy/musescore.nix
hardening/tests/policy/obs-studio.nix
hardening/tests/policy/orca-slicer.nix
hardening/tests/policy/qq.nix
hardening/tests/policy/remmina.nix
hardening/tests/policy/steam.nix
hardening/tests/policy/telegram-desktop.nix
hardening/tests/policy/umu.nix
hardening/tests/policy/wechat.nix
hardening/tests/policy/zoom.nix
hardening/tests/runtime-validation.md
hardening/tests/verify-chromium.py
home/README.md
home/base/README.md
home/base/core/core.nix
home/base/core/editors/Glossary.md
home/base/core/editors/README.md
home/base/core/editors/default.nix
home/base/core/editors/helix/README.md
home/base/core/editors/helix/default.nix
home/base/core/editors/neovim/README.md
home/base/core/editors/neovim/default.nix
home/base/core/git.nix
home/base/core/npm.nix
home/base/core/pip.nix
home/base/core/privacy.nix
home/base/core/shells/config.nu
home/base/core/shells/default.nix
home/base/core/theme.nix
home/base/core/xdg.nix
home/base/core/yazi.nix
home/base/gui/dev-tools.nix
home/base/gui/git-signing.nix
home/base/gui/media.nix
home/base/gui/rime/flypy.custom.yaml
home/base/gui/rime/flypy_user.txt
home/base/gui/terminal/README.md
home/base/gui/terminal/ghostty.nix
home/base/gui/work-gitconfig.nix
home/base/gui/zed-editor.nix
home/base/tui/agents/README.md
home/base/tui/agents/dsh.md
home/base/tui/agents/env.nix
home/base/tui/agents/rules.nix
home/base/tui/agents/skills.nix
home/base/tui/cloud/default.nix
home/base/tui/cloud/terraformrc
home/base/tui/container.nix
home/base/tui/dev-tools.nix
home/base/tui/editors/README.md
home/base/tui/editors/default.nix
home/base/tui/editors/ipython/README.md
home/base/tui/editors/ipython/data-helpers.py
home/base/tui/editors/ipython/default.nix
home/base/tui/editors/packages.nix
home/base/tui/encryption/README.md
home/base/tui/encryption/default.nix
home/base/tui/gpg/README.md
home/base/tui/gpg/default.nix
home/base/tui/password-store/README.md
home/base/tui/password-store/default.nix
home/base/tui/shell/aliases/gcloud.nu
home/base/tui/shell/default.nix
home/base/tui/ssh.nix
home/base/tui/tuios/config.toml
home/base/tui/tuios/default.nix
home/darwin/README.md
home/darwin/default.nix
home/darwin/proxy/default.nix
home/darwin/proxy/proxychains.conf
home/darwin/shell.nix
home/darwin/ssh.nix
home/darwin/terminal.nix
home/hosts/README.md
home/hosts/darwin/darwin-fern.nix
home/hosts/darwin/darwin-frieren.nix
home/hosts/linux/12kingdoms-shoukei.nix
home/hosts/linux/12kingdoms-shoukei/noctalia.toml
home/hosts/linux/12kingdoms-shoukei/wluma.nix
home/hosts/linux/idols-ai.nix
home/hosts/linux/idols-ai/noctalia.toml
home/hosts/linux/idols-aquamarine.nix
home/hosts/linux/idols-kana.nix
home/hosts/linux/idols-ruby.nix
home/linux/README.md
home/linux/base/tools.nix
home/linux/gui/README.md
home/linux/gui/base/README.md
home/linux/gui/base/creative.nix
home/linux/gui/base/dev-tools.nix
home/linux/gui/base/fcitx5/mozc-config1.db
home/linux/gui/base/go-musicfox/config.toml
home/linux/gui/base/go-musicfox/default.nix
home/linux/gui/base/gtk.nix
home/linux/gui/base/hypridle/README.md
home/linux/gui/base/hypridle/activity_monitor.py
home/linux/gui/base/hypridle/default.nix
home/linux/gui/base/hypridle/test_activity_monitor.py
home/linux/gui/base/misc.nix
home/linux/gui/base/noctalia/config/config.toml
home/linux/gui/base/noctalia/default.nix
home/linux/gui/base/note-taking.nix
home/linux/gui/base/vinput/README.md
home/linux/gui/base/vinput/aqua-provider.py
home/linux/gui/base/vinput/config.json
home/linux/gui/base/vinput/default.nix
home/linux/gui/base/xdg/autostart.nix
home/linux/gui/base/xdg/default.nix
home/linux/gui/base/xdg/mime.nix
home/linux/gui/i3/README.md
home/linux/gui/i3/default.nix
home/linux/gui/niri/conf/noctalia-shell.kdl
home/linux/gui/niri/reorder-workspaces.sh
hosts/12kingdoms-shoryu/default.nix
hosts/12kingdoms-shoryu/hardware-configuration.nix
hosts/12kingdoms-shoryu/libvirtd.nix
hosts/12kingdoms-shoryu/microvm.nix
hosts/12kingdoms-shoryu/preservation.nix
hosts/12kingdoms-shoryu/service-user-ids.nix
hosts/12kingdoms-shoukei/README.md
hosts/12kingdoms-shoukei/apple-silicon.nix
hosts/12kingdoms-shoukei/default.nix
hosts/12kingdoms-shoukei/game/default.nix
hosts/12kingdoms-shoukei/hardware-configuration.nix
hosts/12kingdoms-shoukei/niri-hardware.kdl
hosts/12kingdoms-shushou/default.nix
hosts/12kingdoms-shushou/microvm.nix
hosts/12kingdoms-shushou/service-user-ids.nix
hosts/12kingdoms-youko/default.nix
hosts/12kingdoms-youko/homelab-services.nix
hosts/12kingdoms-youko/homelab-services/README.md
hosts/12kingdoms-youko/homelab-services/caddy.nix
hosts/12kingdoms-youko/homelab-services/data-tmpfiles.nix
hosts/12kingdoms-youko/homelab-services/default.nix
hosts/12kingdoms-youko/homelab-services/disko-fs.nix
hosts/12kingdoms-youko/homelab-services/exporters/default.nix
hosts/12kingdoms-youko/homelab-services/gitea.nix
hosts/12kingdoms-youko/homelab-services/grafana/dashboards.nix
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/README.md
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/databases/cloudnative-pg.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/databases/postgresql-database.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/homelab/alertmanager-9578_rev4.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/homelab/gpu.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/homelab/node-exporter-full-1860_rev33.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/homelab/nut-exporter.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/homelab/power-overview.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/homelab/power.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/homelab/smartctl.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/istio/istio-extension-dashboard.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/istio/istio-mesh-dashboard.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/istio/istio-performance-dashboard.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/istio/istio-service-dashboard.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/istio/istio-workload-dashboard.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/istio/pilot-dashboard.gen.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/istio/ztunnel-dashboard.gen.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/kubernetes/k8s-addons-trivy-operator.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/kubernetes/k8s-system-api-server.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/kubernetes/k8s-system-coredns.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/kubernetes/k8s-views-global.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/kubernetes/k8s-views-namespaces.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/kubernetes/k8s-views-nodes.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/kubernetes/k8s-views-pods.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/kubernetes/k8s-views-service.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/kubernetes/kubernetes-persistent-volumes.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/loki-mixin/loki-chunks.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/loki-mixin/loki-deletion.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/loki-mixin/loki-logs.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/loki-mixin/loki-operational.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/loki-mixin/loki-retention.json
hosts/12kingdoms-youko/homelab-services/grafana/dashboards/victoriametrics/victoria-metrics-single.json
hosts/12kingdoms-youko/homelab-services/grafana/datasources.nix
hosts/12kingdoms-youko/homelab-services/grafana/default.nix
hosts/12kingdoms-youko/homelab-services/homepage/bookmarks.yaml
hosts/12kingdoms-youko/homelab-services/homepage/default.nix
hosts/12kingdoms-youko/homelab-services/homepage/services.yaml
hosts/12kingdoms-youko/homelab-services/homepage/settings.yaml
hosts/12kingdoms-youko/homelab-services/homepage/widgets.yaml
hosts/12kingdoms-youko/homelab-services/immich/README.md
hosts/12kingdoms-youko/homelab-services/immich/default.nix
hosts/12kingdoms-youko/homelab-services/jellyfin.nix
hosts/12kingdoms-youko/homelab-services/monitoring/README.md
hosts/12kingdoms-youko/homelab-services/monitoring/alert.nix
hosts/12kingdoms-youko/homelab-services/monitoring/alert_rules/README.md
hosts/12kingdoms-youko/homelab-services/monitoring/alert_rules/argocd-exporter.yml
hosts/12kingdoms-youko/homelab-services/monitoring/alert_rules/blackbox.yml
hosts/12kingdoms-youko/homelab-services/monitoring/alert_rules/coredns-exporter.yml
hosts/12kingdoms-youko/homelab-services/monitoring/alert_rules/etcd-exporter.yml
hosts/12kingdoms-youko/homelab-services/monitoring/alert_rules/flake-inputs.yml
hosts/12kingdoms-youko/homelab-services/monitoring/alert_rules/fluxcd-exporter.yml
hosts/12kingdoms-youko/homelab-services/monitoring/alert_rules/general.yml
hosts/12kingdoms-youko/homelab-services/monitoring/alert_rules/istio-exporter.yml
hosts/12kingdoms-youko/homelab-services/monitoring/alert_rules/kube-state-metrics-exporter.yml
hosts/12kingdoms-youko/homelab-services/monitoring/alert_rules/kubernetes.yml
hosts/12kingdoms-youko/homelab-services/monitoring/alert_rules/loki-exporter.yaml
hosts/12kingdoms-youko/homelab-services/monitoring/alert_rules/node-exporter.yml
hosts/12kingdoms-youko/homelab-services/monitoring/alert_rules/nut-exporter.yml
hosts/12kingdoms-youko/homelab-services/monitoring/alert_rules/postgres-exporter.yml
hosts/12kingdoms-youko/homelab-services/monitoring/alert_rules/rasdaemon.yml
hosts/12kingdoms-youko/homelab-services/monitoring/alert_rules/restic-backup.yml
hosts/12kingdoms-youko/homelab-services/monitoring/alert_rules/storage.yml
hosts/12kingdoms-youko/homelab-services/monitoring/blackbox.nix
hosts/12kingdoms-youko/homelab-services/monitoring/default.nix
hosts/12kingdoms-youko/homelab-services/monitoring/recording_rules/README.md
hosts/12kingdoms-youko/homelab-services/monitoring/recording_rules/k8s.yml
hosts/12kingdoms-youko/homelab-services/monitoring/recording_rules/node-exporter.yml
hosts/12kingdoms-youko/homelab-services/monitoring/victoriametrics.nix
hosts/12kingdoms-youko/homelab-services/nix-cache-proxy.nix
hosts/12kingdoms-youko/homelab-services/oci-containers/default.nix
hosts/12kingdoms-youko/homelab-services/oci-containers/uptime-kuma/default.nix
hosts/12kingdoms-youko/homelab-services/postgresql.nix
hosts/12kingdoms-youko/homelab-services/restic-server-snapshots.nix
hosts/12kingdoms-youko/homelab-services/rustfs.nix
hosts/12kingdoms-youko/homelab-services/sftpgo.nix
hosts/12kingdoms-youko/homelab-services/transmission.nix
hosts/12kingdoms-youko/homelab-services/valkey.nix
hosts/12kingdoms-youko/microvm.nix
hosts/12kingdoms-youko/nfs-golden.nix
hosts/12kingdoms-youko/service-user-ids.nix
hosts/12kingdoms-youko/ups.nix
hosts/12kingdoms-youko/vpn.nix
hosts/README.md
hosts/darwin-fern/default.nix
hosts/darwin-frieren/default.nix
hosts/idols-ai/README.md
hosts/idols-ai/VR.md
hosts/idols-ai/ai/default.nix
hosts/idols-ai/ai/vr.nix
hosts/idols-ai/default.nix
hosts/idols-ai/disko-fs.nix
hosts/idols-ai/hardware-configuration.nix
hosts/idols-ai/hardware-intel.nix
hosts/idols-ai/hardware-nvidia.nix
hosts/idols-ai/neighbour-probe.nix
hosts/idols-ai/niri-hardware.kdl
hosts/idols-ai/openrgb/default.nix
hosts/idols-ai/openrgb/off.json
hosts/idols-ai/preservation.nix
hosts/idols-ai/restic.nix
hosts/idols-ai/secureboot.nix
hosts/idols-akane/README.md
hosts/idols-akane/default.nix
hosts/idols-akane/disko-fs.nix
hosts/idols-akane/oci-containers/default.nix
hosts/idols-akane/virtfs.nix
hosts/idols-aquamarine/IGPU.md
hosts/idols-aquamarine/README.md
hosts/idols-aquamarine/ROCM.md
hosts/idols-aquamarine/asr/default.nix
hosts/idols-aquamarine/asr/server.py
hosts/idols-aquamarine/default.nix
hosts/idols-aquamarine/disko-fs.nix
hosts/idols-aquamarine/hardware-amd-gpu.nix
hosts/idols-aquamarine/hardware-configuration.nix
hosts/idols-aquamarine/hardware-intel-cpu.nix
hosts/idols-aquamarine/hardware-intel-igpu.nix
hosts/idols-aquamarine/idle-suspend.nix
hosts/idols-aquamarine/preservation.nix
hosts/idols-aquamarine/secureboot.nix
hosts/idols-aquamarine/tailscale.nix
hosts/idols-kana/README.md
hosts/idols-kana/default.nix
hosts/idols-ruby/README.md
hosts/idols-ruby/default.nix
hosts/k8s/README.md
hosts/k8s/disko-config/README.md
hosts/k8s/disko-config/host-disko-fs.nix
hosts/k8s/k3s-test-1-master-1/default.nix
hosts/k8s/k3s-test-1-master-2/default.nix
hosts/k8s/k3s-test-1-master-3/default.nix
hosts/k8s/k3s-test-1-worker-1/default.nix
hosts/k8s/k3s-test-1-worker-2/default.nix
hosts/k8s/k3s-test-1-worker-3/default.nix
infra/.gitignore
infra/README.md
infra/rustfs/README.md
infra/rustfs/loki/.terraform.lock.hcl
infra/rustfs/loki/README.md
infra/rustfs/loki/loki.tf
infra/rustfs/loki/main.tf
infra/rustfs/loki/run.sh
infra/rustfs/tf-s3-backend/.terraform.lock.hcl
infra/rustfs/tf-s3-backend/README.md
infra/rustfs/tf-s3-backend/main.tf
infra/rustfs/tf-s3-backend/run.sh
infra/rustfs/tf-s3-backend/tf-s3-backend.tf
lib/README.md
lib/colmenaSystem.nix
lib/genK3sAgentModule.nix
lib/genK3sServerModule.nix
lib/genLibvirtDomainXml.nix
lib/genMicrovmGuestModule.nix
lib/genVmHostModule.nix
lib/macosSystem.nix
lib/systemdHardening.nix
modules/README.md
modules/base/overlays.nix
modules/base/security.nix
modules/base/users.nix
modules/darwin/README.md
modules/darwin/apps.nix
modules/darwin/default.nix
modules/darwin/nix-core.nix
modules/darwin/nix-lan-cache.nix
modules/darwin/security.nix
modules/darwin/ssh.nix
modules/darwin/system.nix
modules/darwin/users.nix
modules/nixos/agent.nix
modules/nixos/base/auditd.nix
modules/nixos/base/btop.nix
modules/nixos/base/btrbk.nix
modules/nixos/base/locate.nix
modules/nixos/base/monitoring.nix
modules/nixos/base/networking/mdns.nix
modules/nixos/base/networking/misc.nix
modules/nixos/base/nix.nix
modules/nixos/base/packages.nix
modules/nixos/base/power-monitoring.nix
modules/nixos/base/remote-builders.nix
modules/nixos/base/restic-backup.nix
modules/nixos/base/trash.nix
modules/nixos/base/zram.nix
modules/nixos/desktop/canokey.nix
modules/nixos/desktop/computer-use.nix
modules/nixos/desktop/containers.nix
modules/nixos/desktop/fhs.nix
modules/nixos/desktop/fonts.nix
modules/nixos/desktop/misc.nix
modules/nixos/desktop/networking/mihomo/gateway-config.nu
modules/nixos/desktop/networking/mihomo/verge-sync.nu
modules/nixos/desktop/networking/sunshine/README.md
modules/nixos/desktop/networking/sunshine/clipboard.nu
modules/nixos/desktop/networking/sunshine/default.nix
modules/nixos/desktop/networking/sunshine/remote-session.nu
modules/nixos/desktop/networking/sunshine/send-clipboard.nu
modules/nixos/desktop/networking/tailscale.nix
modules/nixos/desktop/networking/wireshark.nix
modules/nixos/desktop/nix.nix
modules/nixos/desktop/ssh.nix
modules/nixos/desktop/xdg.nix
modules/nixos/hardware-health.nix
modules/nixos/headless-recovery.nix
modules/nixos/nushell-login.nix
modules/nixos/power.nix
modules/nixos/server/qemu-guest-hardware-configuration.nix
modules/nixos/server/qemu-guest.nix
modules/nixos/server/server-aarch64.nix
modules/nixos/server/server.nix
modules/nixos/server/ssh-agent-sudo.nix
modules/nixos/watchdog.nix
nixos-installer/.gitignore
nixos-installer/README.shoukei.md
opencode.jsonc
outputs/README.md
outputs/aarch64-darwin/default.nix
outputs/aarch64-darwin/src/fern.nix
outputs/aarch64-darwin/src/frieren.nix
outputs/aarch64-darwin/tests/home-manager/expected.nix
outputs/aarch64-darwin/tests/home-manager/expr.nix
outputs/aarch64-darwin/tests/hostname/expected.nix
outputs/aarch64-darwin/tests/hostname/expr.nix
outputs/aarch64-darwin/tests/nixpkgs-config/expected.nix
outputs/aarch64-darwin/tests/nixpkgs-config/expr.nix
outputs/aarch64-linux/default.nix
outputs/aarch64-linux/src/12kingdoms-shoukei.nix
outputs/aarch64-linux/src/idols-akane.nix
outputs/aarch64-linux/tests/btrbk/expected.nix
outputs/aarch64-linux/tests/btrbk/expr.nix
outputs/aarch64-linux/tests/colmena-parity/expected.nix
outputs/aarch64-linux/tests/colmena-parity/expr.nix
outputs/aarch64-linux/tests/cpu-power/expected.nix
outputs/aarch64-linux/tests/cpu-power/expr.nix
outputs/aarch64-linux/tests/home-manager/expected.nix
outputs/aarch64-linux/tests/home-manager/expr.nix
outputs/aarch64-linux/tests/hostname/expected.nix
outputs/aarch64-linux/tests/hostname/expr.nix
outputs/aarch64-linux/tests/kernel/expected.nix
outputs/aarch64-linux/tests/kernel/expr.nix
outputs/aarch64-linux/tests/mihomo-dns/expected.nix
outputs/aarch64-linux/tests/mihomo-dns/expr.nix
outputs/aarch64-linux/tests/nix-system-features/expected.nix
outputs/aarch64-linux/tests/nix-system-features/expr.nix
outputs/aarch64-linux/tests/remote-builders/expected.nix
outputs/aarch64-linux/tests/remote-builders/expr.nix
outputs/aarch64-linux/tests/security-apparmor/expected.nix
outputs/aarch64-linux/tests/security-apparmor/expr.nix
outputs/aarch64-linux/tests/security-audit/expected.nix
outputs/aarch64-linux/tests/security-audit/expr.nix
outputs/aarch64-linux/tests/security-container-groups/expected.nix
outputs/aarch64-linux/tests/security-container-groups/expr.nix
outputs/aarch64-linux/tests/security-exporters/expected.nix
outputs/aarch64-linux/tests/security-exporters/expr.nix
outputs/aarch64-linux/tests/security-firewall/expected.nix
outputs/aarch64-linux/tests/security-firewall/expr.nix
outputs/aarch64-linux/tests/security-k3s-kubeconfig/expected.nix
outputs/aarch64-linux/tests/security-k3s-kubeconfig/expr.nix
outputs/aarch64-linux/tests/security-kernel/expected.nix
outputs/aarch64-linux/tests/security-kernel/expr.nix
outputs/aarch64-linux/tests/security-ssh-auth/expected.nix
outputs/aarch64-linux/tests/security-ssh-auth/expr.nix
outputs/aarch64-linux/tests/security-ssh-x11/expected.nix
outputs/aarch64-linux/tests/security-ssh-x11/expr.nix
outputs/aarch64-linux/tests/shoukei-logind/expected.nix
outputs/aarch64-linux/tests/shoukei-logind/expr.nix
outputs/x86_64-linux/nixos-tests/idols-ruby.nix
outputs/x86_64-linux/src/12kingdoms-shoryu.nix
outputs/x86_64-linux/src/12kingdoms-shushou.nix
outputs/x86_64-linux/src/12kingdoms-youko.nix
outputs/x86_64-linux/src/idols-ai.nix
outputs/x86_64-linux/src/idols-aquamarine.nix
outputs/x86_64-linux/src/idols-kana.nix
outputs/x86_64-linux/src/idols-ruby.nix
outputs/x86_64-linux/src/k3s-test-1-master-1.nix
outputs/x86_64-linux/src/k3s-test-1-master-2.nix
outputs/x86_64-linux/src/k3s-test-1-master-3.nix
outputs/x86_64-linux/src/k3s-test-1-worker-1.nix
outputs/x86_64-linux/src/k3s-test-1-worker-2.nix
outputs/x86_64-linux/src/k3s-test-1-worker-3.nix
outputs/x86_64-linux/tests/agent-profile/expected.nix
outputs/x86_64-linux/tests/agent-profile/expr.nix
outputs/x86_64-linux/tests/btrbk/expected.nix
outputs/x86_64-linux/tests/btrbk/expr.nix
outputs/x86_64-linux/tests/computer-use-headless/expected.nix
outputs/x86_64-linux/tests/computer-use-headless/expr.nix
outputs/x86_64-linux/tests/cpu-power/expected.nix
outputs/x86_64-linux/tests/cpu-power/expr.nix
outputs/x86_64-linux/tests/home-manager-xdg/expected.nix
outputs/x86_64-linux/tests/home-manager-xdg/expr.nix
outputs/x86_64-linux/tests/home-manager/expected.nix
outputs/x86_64-linux/tests/home-manager/expr.nix
outputs/x86_64-linux/tests/hostname/expected.nix
outputs/x86_64-linux/tests/hostname/expr.nix
outputs/x86_64-linux/tests/idols-ai-gpu/expected.nix
outputs/x86_64-linux/tests/idols-ai-gpu/expr.nix
outputs/x86_64-linux/tests/idols-ai-net/expected.nix
outputs/x86_64-linux/tests/idols-ai-net/expr.nix
outputs/x86_64-linux/tests/idols-ai-voice-input/expected.nix
outputs/x86_64-linux/tests/idols-ai-voice-input/expr.nix
outputs/x86_64-linux/tests/idols-aquamarine/expected.nix
outputs/x86_64-linux/tests/idols-aquamarine/expr.nix
outputs/x86_64-linux/tests/k3s-api-endpoint/expected.nix
outputs/x86_64-linux/tests/k3s-api-endpoint/expr.nix
outputs/x86_64-linux/tests/k3s-node-home-manager/expected.nix
outputs/x86_64-linux/tests/k3s-node-home-manager/expr.nix
outputs/x86_64-linux/tests/kernel/expected.nix
outputs/x86_64-linux/tests/kernel/expr.nix
outputs/x86_64-linux/tests/microvm-guest-parity/expected.nix
outputs/x86_64-linux/tests/microvm-guest-parity/expr.nix
outputs/x86_64-linux/tests/nix-system-features/expected.nix
outputs/x86_64-linux/tests/nix-system-features/expr.nix
outputs/x86_64-linux/tests/nixpak-policy/expected.nix
outputs/x86_64-linux/tests/nixpak-policy/expr.nix
outputs/x86_64-linux/tests/remote-builders/expected.nix
outputs/x86_64-linux/tests/remote-builders/expr.nix
outputs/x86_64-linux/tests/security-apparmor/expected.nix
outputs/x86_64-linux/tests/security-apparmor/expr.nix
outputs/x86_64-linux/tests/security-audit/expected.nix
outputs/x86_64-linux/tests/security-audit/expr.nix
outputs/x86_64-linux/tests/security-container-groups/expected.nix
outputs/x86_64-linux/tests/security-container-groups/expr.nix
outputs/x86_64-linux/tests/security-exporters/expected.nix
outputs/x86_64-linux/tests/security-exporters/expr.nix
outputs/x86_64-linux/tests/security-firewall/expected.nix
outputs/x86_64-linux/tests/security-firewall/expr.nix
outputs/x86_64-linux/tests/security-k3s-kubeconfig/expected.nix
outputs/x86_64-linux/tests/security-k3s-kubeconfig/expr.nix
outputs/x86_64-linux/tests/security-k3s-pod-firewall/expected.nix
outputs/x86_64-linux/tests/security-k3s-pod-firewall/expr.nix
outputs/x86_64-linux/tests/security-kernel/expected.nix
outputs/x86_64-linux/tests/security-kernel/expr.nix
outputs/x86_64-linux/tests/security-postgres-auth/expected.nix
outputs/x86_64-linux/tests/security-postgres-auth/expr.nix
outputs/x86_64-linux/tests/security-service-hardening/expected.nix
outputs/x86_64-linux/tests/security-service-hardening/expr.nix
outputs/x86_64-linux/tests/security-ssh-auth/expected.nix
outputs/x86_64-linux/tests/security-ssh-auth/expr.nix
outputs/x86_64-linux/tests/security-ssh-x11/expected.nix
outputs/x86_64-linux/tests/security-ssh-x11/expr.nix
outputs/x86_64-linux/tests/ups-metrics/expected.nix
outputs/x86_64-linux/tests/ups-metrics/expr.nix
outputs/x86_64-linux/tests/youko-metrics/expected.nix
outputs/x86_64-linux/tests/youko-metrics/expr.nix
outputs/x86_64-linux/tests/youko-nix-cache-proxy/expected.nix
outputs/x86_64-linux/tests/youko-nix-cache-proxy/expr.nix
outputs/x86_64-linux/tests/youko-tmpfiles/expected.nix
outputs/x86_64-linux/tests/youko-tmpfiles/expr.nix
overlays/README.md
overlays/default.nix
overlays/nur-ryan4yin.nix
scripts/gpg_canokey.py
scripts/shoukei-home-wifi-static.nu
scripts/tests/test_gpg_canokey.py
scripts/tests/test_wake.py
scripts/wake.py
secrets/darwin.nix
templates/bevy/Justfile
templates/bevy/flake.nix
tests/security-auditd.nix
tests/security-exporters.nix
tests/security-preservation-etc.nix
utils.nu
vars/README.md
vars/networking.nix
vars/ports.nix
```

</details>

<details>
<summary>完全相同（23 个文件）</summary>

```text
hardening/nixpaks/modules/desktop-base.nix
hardening/nixpaks/modules/desktop-integration.nix
hardening/nixpaks/modules/gaming-policy.nix
hardening/nixpaks/modules/network.nix
hardening/nixpaks/modules/portal-groups.nix
hardening/nixpaks/modules/xdg-storage.nix
hardening/nixpaks/steam.nix
hardening/nixpaks/umu.nix
home/base/core/default.nix
home/base/gui/default.nix
home/base/gui/terminal/default.nix
home/base/tui/agents/default.nix
home/base/tui/default.nix
home/linux/base/default.nix
home/linux/gui/base/default.nix
home/linux/gui/default.nix
modules/base/default.nix
modules/nixos/base/networking/default.nix
modules/nixos/desktop/networking/default.nix
modules/nixos/desktop/networking/mihomo/default.nix
modules/nixos/desktop/networking/mihomo/generate.nu
modules/nixos/desktop/networking/mihomo/policy.yaml
modules/nixos/desktop/networking/mihomo/sources.example.yaml
```

</details>
