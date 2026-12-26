# iris-uv 设备档案

**I.R.I.S 台式工作站** · 2026-12-26

用于游戏、串流、AI 与长期计算。优先保证稳定和能效，保留原厂加速，减少轻负载时风扇突然提速。

主机使用 **BIOS 2604**。本次从 NixOS 第 **22** 代启动，已切换到第 **24** 代。
UV 可直接运行 Codex，接手前先读[双机交接](./handoff.md)。
Linux 已重新报告 `rdseed`。本页记录实机状态和 BIOS 设置，后者需要在刷写固件或恢复默认值后手动复核。

## 分工

**`iris-uv` 负责 I.R.I.S 的全部编译任务**，包括为 [T430（`iris-crimson`）](./iris-crimson.md)
编译系统、内核、驱动和应用。构建时优先复用缓存，缺少的部分由 UV 编译。

T430 可远程发起任务、核对产物和部署。它在编译 ncmpcpp 时曾达到 99 °C。
目前尚未启用 Nix 自动远程构建，从 T430 发起编译时通过 SSH 在 UV 上执行。
若 UV 不可用，暂停编译并报告原因，不回退到 T430 本地编译。

## 硬件

| 部件   | 型号与配置                                                                                       |
| ------ | ------------------------------------------------------------------------------------------------ |
| 主板   | ASUS ROG CROSSHAIR X870E HERO，UEFI                                                              |
| 处理器 | AMD Ryzen 9 9950X，16 核 32 线程                                                                 |
| 内存   | 32 GiB DDR5，BIOS 目标速率 4800 MT/s，自动设置                                                   |
| 显卡   | NVIDIA GeForce RTX 5090，驱动 620.85.02，开放内核模块。实测 BAR1 映射 32 GiB                     |
| 显示   | 主屏直连独显，[Niri 输出](../hosts/iris-uv/niri-hardware.kdl)为 DP-1，4K，缩放 1.5 倍            |
| 散热   | ROG Ryujin 系列一体式水冷。BIOS 有转速读数的接口为 CPU_OPT、CHA_FAN2、AIO_PUMP，CPU_FAN 显示 N/A |
| 系统盘 | Samsung SSD 990 PRO 1 TB，NVMe。约 600 MiB EFI 分区，余下为 Btrfs，含 32 GiB 交换文件            |
| 数据盘 | WDC WD4000FYYZ-03UL1B1 4 TB，SATA，Btrfs，挂载于 `/data`                                         |
| 网络   | 有线在用 `enp12s0`（RTL8126A，r8169），另有 `eno1`（igc）。板载 MT7927 提供 Wi-Fi 和蓝牙         |

## BIOS 调整记录

2026-12-23 从 **0606** 升级到 **2604**。Linux 读取的 CPU 微码从 `0x0b404023` 变为
`0x0b40403b`。以下七项来自升级后的 F10 保存确认页，表中原值是本次调整前的值。重启后已核实固件版本，尚未逐项回读设置。

| BIOS 菜单                                   | 选项                      | 原值     | 目标值   | 用途                           |
| ------------------------------------------- | ------------------------- | -------- | -------- | ------------------------------ |
| Extreme Tweaker → Precision Boost Overdrive | Precision Boost Overdrive | Auto     | Disabled | 保留原厂加速策略               |
| 高级 → 高级电源管理（APM）                  | 断电恢复后电源状态        | 电源关闭 | 上次状态 | 来电时按断电前的开关机状态处理 |
| 高级 → 高级电源管理（APM）                  | 由 PCI-E 设备唤醒         | 关闭     | 开启     | 为 T430 远程开机准备           |
| 监控 → Q-Fan 设置                           | 处理器风扇加速            | 级别 0   | 级别 2   | 减少短时温升引起的转速突变     |
| 监控 → Q-Fan 设置                           | 处理器风扇减速            | 级别 0   | 级别 4   | 延缓回落                       |
| 监控 → Q-Fan 设置 → 机箱风扇设置            | 机箱风扇 2 加速           | 级别 0   | 级别 3   | 减少机箱风扇频繁提速           |
| 监控 → Q-Fan 设置 → 机箱风扇设置            | 机箱风扇 2 减速           | 级别 0   | 级别 4   | 延缓回落                       |

其余关键设置保持原值，便于恢复时核对。

- Core Performance Boost、SMT、Global C-state、IOMMU 和内存频率均为 Auto。SVM、NX、PSS 开启。
- 大于 4G 地址空间解码和 Resize BAR 开启，MMIO 限制 40 bit（1 TB），SR-IOV 关闭。
- 处理器风扇和机箱风扇 2 用标准曲线，温度源为处理器。AIO_PUMP 保持全速。ErP、最大节能、RTC 唤醒均关闭。

## 系统与部署履历

主机名 `iris-uv`，平台
`x86_64-linux`，引导器 systemd-boot。根 Flake 的[桌面输出](../outputs/x86_64-linux/src/iris-uv.nix)为
`uv-niri`，对应[主机配置](../hosts/iris-uv/default.nix)和[用户配置](../home/hosts/linux/iris-uv.nix)。

| NixOS 代数 | 变更与验证                                                                                                                                             |
| ---------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| 2          | 冷启动验证 RTX 5090、Niri、SSH 公钥登录、持久挂载、数据盘与交换文件                                                                                    |
| 4          | [Sunshine](../hosts/iris-uv/hardware-nvidia.nix) 交给 Nix 管理，NVENC 探测通过，T430 的 Moonlight 已配对                                               |
| 5–7        | 启用 [Nixpak 游戏环境](../docs/gaming.md)、bluetui、iwd 和 impala。Steam 与《白银之城》国服启动器窗口已验证。与 T430 共用 Niri 工作区和 Gruvbox Waybar |
| 8–11       | 接入 greetd 和 tuigreet，当时将登录页留在 TTY1，系统启动输出转到 TTY5，TTY2 备用。见[登录恢复](../docs/git.md#恢复桌面登录)                            |
| 12         | Linux 7.3.8 上修复 MSFT8000 的 I²C 重复注册。升级 BIOS 后仍未见该错误，两个 ITE8853 节点均在                                                           |
| 13         | 启用 Gruvbox 文字控制台色板和双色棱镜登录主题。已确认从本代启动，系统控制台为 TTY5                                                                     |
| 14         | 安装单行应用启动器，登录页棱镜两面统一为米色。`Mod+D` 对应的启动器开关已验证，Niri 和 Sunshine 均保持运行。新登录页待重启实测                          |
| 15         | 保留 7.3.8 内核。取消 TTY5 专用控制台，改为[登录前等待和清屏](../docs/git.md#恢复桌面登录)。已验证虚拟终端显示和超时，待重启检查实际画面               |

第 18 代启用 MPD 与 ncmpcpp。第 21 代接入 Podman、NVIDIA CDI 和 Basalt，第 22 代加入
zswap 与 Niri 显存池规则。第 23 代启用独立的 Mihomo，第 24 代加入终端和阅读工具。
第 25 代由 Home Manager 提供[微信和 QQ](./handoff.md#uv-的微信和-qq)，并配置 Qt 会话变量。
第 26 代与 T430 共用[隐藏标题栏的 Zathura 配置](./handoff.md#两台的-zathura)。
第 27 代与 T430 一同换用 [Dunst 桌面通知](./handoff.md#两台的桌面通知)。
第 28 代与 T430 一同启用 [Qt 的 Gruvbox 主题](./handoff.md#两台的-qt-主题)。
各阶段验证范围见[部署记录](../docs/deployment-history.md)。

两盘均未加密。普通重启会重建上限为 4
GiB 的 tmpfs 根目录，个人文件按[持久化清单](../hosts/iris-uv/preservation.nix)保留，`/data`
独立挂载。
**使用当前[离线安装器](../nixos-installer/README.md)正式重装会重置两块盘**，重装前需另行备份。NixOS 回滚不会回退主板固件。

## 2026-12-23 启动复核

旧固件下内核屏蔽了 RDSEED。升级后 `/proc/cpuinfo` 已有 `rdseed`，本次内核日志未见原提示。
`nvidia-smi` 能识别显卡，`systemctl --failed` 未列出失败的系统单元。

| 启动后时间  | 内核记录                              | 复核结果                                                   |
| ----------- | ------------------------------------- | ---------------------------------------------------------- |
| 4.097143 秒 | `asus_wmi` 未能注册 LPS0 睡眠处理程序 | 警告。当前睡眠模式为 `s2idle [deep]`，尚未实测挂起与恢复   |
| 4.118003 秒 | `nvidia-nvlink` 开始初始化 NVLink     | 普通信息，优先级 6                                         |
| 4.119013 秒 | 消息正文为空                          | 错误级别，优先级 3。尚不能确定来源或是否对应屏幕上的时间戳 |

复查最近四次启动，NVLink 初始化信息之后约 1–2 毫秒均有一条空记录，四次均未查到
`NVRM: Xid`。在
[620.85.02 的驱动源码](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/620.85.02/kernel-open/nvidia/nvlink_linux.c#L343-L345)
中，初始化提示使用信息级别。[内核控制台](https://docs.kernel.org/core-api/printk-basics.html)当前阈值为 4，
会显示级别 3 的空消息并留下时间戳，级别 6 的提示只进日志。该现象出现在登录前。
[社区有类似记录](https://askubuntu.com/questions/1484047/how-to-suppress-kernel-messages-and-keep-the-splash-screen)。
保留原有日志级别，便于发现其他内核错误。

### 待验证

- [ ] 核对有线网卡的魔术包设置，再用 T430 实测关机唤醒。活动网口 `enp12s0` 的 `device/power/wakeup`
      为 `disabled`，未接通的 `eno1` 为 `enabled`。
- [ ] 分别观察打开软件和持续负载时的温度、转速与噪声。一次采样中 CPU_OPT 为 2574 RPM，水泵为 3480
      RPM，水冷内置风扇为 930 RPM，冷却液为 36.5 °C。采样时未记录负载。
- [ ] 实测无线联网和 USB-C 外设。系统已枚举蓝牙控制器 `hci0` 和无线设备 `phy0`。

换内核时复查[仅限 7.3.8 的 ACPI 补丁](../docs/reference-differences.md#内核与主板)，更新固件包时复查
[MT7927 蓝牙固件](../hosts/iris-uv/hardware-bluetooth.nix)。
