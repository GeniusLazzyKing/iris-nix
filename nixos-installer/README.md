# iris-uv 离线安装器

按
[ai 的安装入口](https://github.com/ryan4yin/nix-config/tree/43ff25c795ab756587ece6133704e50ce1377355/nixos-installer)
和
[主机目录](https://github.com/ryan4yin/nix-config/tree/43ff25c795ab756587ece6133704e50ce1377355/hosts/idols-ai)
改编，见
[MIT 许可](../docs/ryan4yin-LICENSE.txt)。本机取消 LUKS，增加一块独立的机械盘、离线 ISO 和双盘检查。安装的是能登录的 NixOS 基础系统，主机名为
`iris-uv`，Flake 输出为 `uv`。之后再部署桌面、显卡驱动和个人配置。

## 空间和重启

| 位置                                | 用途                                        | 普通重启                           |
| ----------------------------------- | ------------------------------------------- | ---------------------------------- |
| 三星 990 PRO 1 TB                   | 约 600 MiB 用于 UEFI 引导，余下为 Btrfs     | 保留文件系统                       |
| `/nix`、`/persistent`、`/snapshots` | 系统软件、保留清单、快照目录，共享 SSD 空间 | 保留，未配置自动快照               |
| `/tmp`、`/swap`                     | SSD 临时目录、固定 32 GiB 的交换文件        | 清理临时目录，交换文件用于内存周转 |
| `/`                                 | 内存根目录，按需使用，最多 4 GiB            | 清空                               |
| 西数 4 TB                           | 一个 Btrfs 数据分区，挂载在 `/data`         | 保留                               |

[清单](../hosts/iris-uv/preservation.nix)沿用 ai 的用户目录，仓库目录改成
`~/iris-nix`，不启用 btrbk。例如 `~/codes/项目`、`~/Downloads` 和 `/data/项目` 会保留，`~/项目`
会丢失。两盘均未加密。**每次执行正式安装都会重建两块盘，包括 /data。**

## 在 T430 构建

在完整 Git 仓库的 `nixos-installer`
内执行，子 Flake 需要上级的模块。其锁文件单独固定 Disko 和 preservation，nixpkgs 与主仓库锁定版本一致。

```sh
nix build .#nixosConfigurations.uv-iso.config.system.build.isoImage --no-update-lock-file
sha256sum result/iso/iris-uv-installer.iso
```

## 在目标主机安装

1. 把 C 盘和 D 盘中的重要文件备份到 NAS 或其他机器并抽查恢复。安装会删除 Windows、恢复分区及机械盘上全部数据。断开无关硬盘。
2. 将已校验的镜像写入可清空的 U 盘。从 U 盘以 UEFI 模式启动。镜像未签名，启用安全启动时可能无法引导。
3. 在安装环境运行
   `sudo iris-install`。此命令只读检查两盘的型号、字节数、总线、唯一匹配、挂载状态及分区标签，核对显示的序列号尾号。检查失败时请停下核对设备。
4. 确认备份可用后才运行
   `sudo iris-install --install`。在本机输入两次新登录密码和屏幕要求的确认短语。确认后自动调用 Disko 和 nixos-install。等待成功提示，再重启并移除 U 盘。
5. 以 `zzy` 登录文本控制台，用 `findmnt /data` 和 `swapon --show`
   检查。保持对安装介质和机器的物理控制。未预置密码、SSH 私钥或代理订阅。

## 安装后部署桌面

安装器的 `uv` 提供文本登录。以 `zzy` 登录后，若需 SSH，先将管理机公钥加入
`~/.ssh/authorized_keys`。系统已禁用 SSH 密码登录。

将完整配置同步到 `~/iris-nix`，Niri 的外部链接依赖该目录。使用 Git 工作树时，确认新增模块已被
Git 跟踪。也可以同步不含 `.git` 的完整配置目录。

```sh
cd ~/iris-nix
system=$(nix build .#nixosConfigurations.uv-niri.config.system.build.toplevel --no-link --print-out-paths --no-update-lock-file) &&
  sudo nixos-rebuild switch --store-path "$system"
```

首次从 Nouveau 切换到 NVIDIA 后，正常关机并断电冷启动。在 tuigreet 登录页输入用户名和密码，
由 greetd 通过 Home Manager 的会话脚本启动 Niri。登录后用 `nvidia-smi`、
`bluetoothctl show` 和 `findmnt /etc/ssh` 验证驱动、蓝牙和持久挂载。
登录异常时可从[备用文字控制台](../docs/git.md#恢复桌面登录)检查服务。
