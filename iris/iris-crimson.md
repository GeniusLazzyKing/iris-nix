# iris-crimson 设备档案

**I.R.I.S 移动工作站** · 2026-12-26

ThinkPad T430 与 UV 共同维护 `iris-nix`，也是连接 `iris-uv` 的 Moonlight 客户端。
本次从 NixOS 第 **55** 代启动，已切换到第 **60** 代。见[双机交接](./handoff.md)。

## 硬件

| 部件   | 型号与配置                                                                                     |
| ------ | ---------------------------------------------------------------------------------------------- |
| 机型   | Lenovo ThinkPad T430，2347G4U                                                                  |
| 固件   | UEFI BIOS G1ET93WW（2.53），2013-03-08                                                         |
| 处理器 | Intel Core i7-3520M，2 核 4 线程，基频 2.90 GHz                                                |
| 内存   | 16 GiB，系统可用容量约 15.4 GiB                                                                |
| 内屏   | Intel HD Graphics 4000，i915。接口编号随启动顺序变化，第 53 代为 LVDS-2，本次为 LVDS-1         |
| 独显   | NVIDIA NVS 5400M（GF108M），1 GiB DDR3，Nouveau，VBIOS 70.08.b7.02.02                          |
| 外接屏 | 独显 DP-2，2560 × 1440，约 75 Hz，见 [Niri 输出](../hosts/iris-crimson/niri-hardware.kdl)      |
| 系统盘 | TS256GMSA370，238.5 GiB，EFI 分区约 1 GiB，交换分区 20 GiB，根分区 ext4                        |
| 用户盘 | HITACHI HTS725050A7E630，465.8 GiB，ext4，挂载于 `/home`                                       |
| 数据盘 | ST500LM021-1KJ152，465.8 GiB，ext4，挂载于 `/data`                                             |
| 网络   | Intel 82579LM 有线网卡（e1000e），Centrino Advanced-N 6205 无线网卡（iwlwifi），iwd 管理 Wi-Fi |

## 系统与显示

主机名 `iris-crimson`，平台 `x86_64-linux`，引导器 systemd-boot。
Flake 输出 [crimson-niri](../outputs/x86_64-linux/src/iris-crimson.nix) 组合了
[主机配置](../hosts/iris-crimson/default.nix)和[用户配置](../home/hosts/linux/iris-crimson.nix)。
磁盘挂载见[硬件配置](../hosts/iris-crimson/hardware-configuration.nix)。

第 54 代登录页在 TTY1，TTY2 备用，内核控制台在 TTY5。
第 **55** 代保留 Linux **6.18.67** 内核。
新配置取消 TTY5 专用控制台，改为[登录前等待和清屏](../docs/git.md#恢复桌面登录)。
已验证虚拟终端显示和超时。第 54 代的诊断项曾实测外接屏、Niri 和 greetd。
[显示切换服务](../hosts/iris-crimson/hardware-nvidia.nix)将 TTY1 至 TTY6 优先映射到已接通的独显
DisplayPort，拔线后切回核显内屏。桌面输出由 Niri 管理。排查时保留 Nouveau，以免丢失外接屏。

## 2026-12-23 独显固件读取报错

12 月 20 日至 23 日连续核对的 7 次启动都出现了 `AE_AML_BUFFER_LIMIT`。屏幕短暂显示三条错误，
随后正常进入登录页。第 53 代的内核日志记录如下。

| 启动后时间 | 事件                                                                           |
| ---------- | ------------------------------------------------------------------------------ |
| 7.330 秒   | Nouveau 识别到独显 GF108                                                       |
| 7.365 秒   | ACPI 字段 `TBF3` 从 32 KiB 缓冲区的末尾再请求 4 KiB，`GETB` 和 `_ROM` 相继中止 |
| 7.365 秒   | 同一驱动随后报告 VBIOS 版本 `70.08.b7.02.02`，普通日志未说明采用了哪个来源     |
| 7.538 秒   | DRM 完成 Nouveau 初始化。进入桌面后 DP-2 已连接并启用                          |

保留控制台日志级别 4。未禁用 ACPI，未强制指定 VBIOS 来源，未刷写 BIOS。
[联想 2.82 更新说明](https://download.lenovo.com/pccbbs/mobiles/g1uj49uc.txt)未明确列出这个问题的修复。
按官方说明，升级至 2.74 或更高版本后，不能通过官方流程回退到 2.74 之前的版本。

### 第 54 代诊断结果

20:22 从 `nouveau-diagnostic` 启动，确认内核收到了 `nouveau.debug=bios=debug`。
**第一段 VBIOS 校验通过。错误发生在继续查找下一段镜像头时。**

| 读取方式 | 日志与结果                                                                                |
| -------- | ----------------------------------------------------------------------------------------- |
| PRAMIN   | `not enabled`，本次不可用                                                                 |
| PROM     | 签名 `37e7` 无法识别，`image 0 invalid`，得分 0                                           |
| ACPI     | 第一段为 63,488 字节，得分 4，最终记录 `using image from ACPI`，版本仍为 `70.08.b7.02.02` |

日志在 `AE_AML_BUFFER_LIMIT` 后紧接着记录 `0000f800: header fetch failed`。
偏移 `0xf800` 正好等于第一段的长度。按 Linux 6.18.67 的
[镜像探测逻辑](https://github.com/gregkh/linux/blob/v6.18.67/drivers/gpu/drm/nouveau/nvkm/subdev/bios/shadow.c#L51-L106)
和
[ACPI 读取逻辑](https://github.com/gregkh/linux/blob/v6.18.67/drivers/gpu/drm/nouveau/nvkm/subdev/bios/shadowacpi.c#L59-L77)，
第一段按 4 KiB 对齐后已读到 64 KiB。驱动又从 62 KiB 处探测 4 KiB 的镜像头，需要再读取一页。
这次额外读取触发固件的缓冲区边界错误。驱动随后在 `0xf800` 读到无效签名 `0000`，仍使用第一段。

8.860 秒时 Nouveau 初始化完成，11.292 秒时 greetd 启动。Niri 中 DP-2 为 2560 × 1440、74.999 Hz。
未测试拔线切回内屏。未强制使用 PRAMIN 或 PROM，也没有证据表明指定 ACPI 能避开这次探测。

EFI 一次性选择已清除。仓库和第 55 代均已移除临时配置，第 54 代仍可手动选择诊断项。
后续复查时用 `journalctl --list-boots` 找到对应的启动编号，
替换下方的 `0`。

```sh
journalctl -k -b 0 --no-pager -g 'Command line:.*nouveau\.debug=bios=debug'
journalctl -k -b 0 --no-pager -g 'nouveau.*bios:|AE_AML_BUFFER_LIMIT|failed to evaluate ROM|Initialized nouveau'
niri msg outputs
```

后续可单独测试在已有数据足够判断下一段签名无效时停止探测，保留第一段的读取和校验。
验收时需确认报错消失、VBIOS 版本不变，并复查登录页、DP-2 和拔线切回内屏。
