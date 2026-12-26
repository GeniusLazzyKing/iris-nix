# 在 NAS 上部署 iris-infrared

UGOS Pro 管理存储池。I.R.I.S 服务运行在独立的 x86_64 NixOS 客户机里。
当前 DXP4800 Plus 使用[系统 libvirt](#用-libvirt-管理)管理虚拟机。另可通过绿联界面新建虚拟机。
更换 NAS 时，先在新设备建同规格的虚拟机，启动官方 ISO，再从 UV 用一条命令安装。
仓库的安装工具只连接虚拟机内的官方 ISO。创建和管理 libvirt 虚拟机另需 NAS 管理权限。

主机拆分参考
[ryan4yin 的服务器模块](https://github.com/ryan4yin/nix-config/tree/125673aece230cbaeb400c7271e6481e9e5ad1b5/modules/nixos/server)
和
[youko 入口](https://github.com/ryan4yin/nix-config/blob/125673aece230cbaeb400c7271e6481e9e5ad1b5/outputs/x86_64-linux/src/12kingdoms-youko.nix)。
这里沿用本仓库的主机工厂、账号和锁定版本，使用 DHCP 和独立数据盘，无需桌面或私有配置库。

## 准备虚拟机

从 [NixOS 官网](https://nixos.org/download/) 下载 Minimal ISO 的 **64-bit Intel/AMD**
版，核对对应的 SHA-256。已验证的安装环境为
[26.11.3468.a70507a5bf7d](https://releases.nixos.org/nixos/26.11/nixos-26.11.3468.a70507a5bf7d/nixos-minimal-26.11.3468.a70507a5bf7d-x86_64-linux.iso)，
SHA-256 为 `0187f41bb375c8afe0d307d71a3e3ba5677f4526a4004a426328949abb706389`。
ISO 只负责启动和接收镜像。系统和服务由仓库的 `flake.lock` 决定。

参照[绿联虚拟机说明](https://support.ugnas.com/detail/article/zh-CN/230)创建客户机。
只挂载两块独立的虚拟磁盘，**不要直通 NAS 物理盘或已有存储池**。

| 项目   | 配置                                                               |
| ------ | ------------------------------------------------------------------ |
| 主机   | x86_64 KVM/QEMU，UEFI，关闭该虚拟机的 Secure Boot                  |
| 资源   | 2 vCPU，4 GiB 内存，保留图形控制台                                 |
| 系统盘 | 第一块 VirtIO Block，`/dev/vda`，全新 64 GiB 或 64 GB              |
| 数据盘 | 第二块 VirtIO Block，`/dev/vdb`，建议 200 GiB 起，至少 200 GB      |
| 网络   | VirtIO 网卡，DHCP，UV 能直连虚拟机的 TCP 22，客户端能访问 TCP 8100 |

两块盘的逻辑扇区均为 512 字节。两块虚拟盘在同一物理盘上，仍需异机备份。优先用已有的局域网桥接网络，
只看到 `virbr*` 不能证明局域网可达。不要只为这次安装修改 NAS 管理口。

## 用 libvirt 管理

在 NAS 上用 `qemu:///system` 管理 `iris-infrared`。绿联界面可能看不到这台客户机。
先在 NAS 运行以下只读命令，核对实例、磁盘和客户机地址。不要在图形界面重复创建或挂载同一组磁盘。

```sh
sudo virsh -c qemu:///system dominfo iris-infrared
sudo virsh -c qemu:///system domblklist iris-infrared --details
sudo virsh -c qemu:///system domifaddr iris-infrared --source agent
sudo virsh -c qemu:///system dumpxml iris-infrared --inactive
```

本次过渡部署在第 3 卷。该卷有读错记录，只存放可重建的系统和缓存，保留 UV 上的恢复包。
换盘时先关机，在健康卷新建独立目录。复用配置前核对以下项目。

- `system.qcow2` 和 `data.qcow2` 分别接到 VirtIO Block 的 `vda`、`vdb`，生产实例从系统盘启动。
- 使用 OVMF UEFI 和独立的 NVRAM 文件。核对新 NAS 的固件路径、卷挂载顺序和 libvirt 自启状态。
- UV 的 `result-infrared-libvirt/domain.xml` 是本机部署时的非活动定义，和离线包分别保存。
  在该目录用 `sha256sum -c SHA256SUMS` 校验。文件含实例标识，保留在本地。
  换机时先核对磁盘、网络和固件路径，旧实例下线后再使用相同的 MAC 和 UUID。
- 使用 VirtIO 网卡和 QEMU Guest Agent 通道。此机的 `vnet-bridge1` 对应联网的 `eth1`，
  换设备时重新确认。DHCP 地址可能变化，取包和 SSH 都使用客户机地址。
- UV 与 T430 分别保管各自的 `~/.ssh/iris-infrared`。重装时重新授权两把公钥并通过可信控制台
  核对新主机指纹。首次部署后添加的公钥不会自动进入旧的离线镜像。

```sh
ssh -o IdentitiesOnly=yes -i ~/.ssh/iris-infrared zzy@<VM-IP>
curl -fsS http://<VM-IP>:8100/nix-cache-info
```

## 从官方 ISO 安装

1. 在虚拟机控制台启动 Minimal ISO，进入自动登录的 `nixos` 账号。执行以下命令，给
   **安装环境** 设置一次性密码，记下这台虚拟机的 IPv4 和 SSH 指纹。

   ```sh
   passwd
   ip -br -4 addr
   ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
   ```

2. 在 UV 的 Kitty 中，选择下面一种方式。将 `<VM-IP>` 换成上一步的地址，不能填 NAS
   管理地址。默认 SSH 端口为 22，使用端口映射时可在地址后加端口号。

   **直接用配置归档**。将 `iris-nix.tar.gz` 放在当前目录。只需保留这一个配置文件，
   里面已包含主机配置、安装工具和锁文件。Nix 首次构建需要能获取锁定的依赖。

   ```sh
   nix run --no-update-lock-file "tarball+file://$PWD/iris-nix.tar.gz#deploy-infrared" -- --install <VM-IP>
   ```

   **使用仓库**。在包含全部新增文件的仓库根目录或解压的源码目录运行。
   Git 工作树中未跟踪的文件不会进入 Flake。

   ```sh
   nix run --no-update-lock-file .#deploy-infrared -- --install <VM-IP>
   ```

   **使用已构建的离线包**。在离线目录用 Bash、OpenSSH 和 GNU 核心工具运行。
   先从可信备份核对校验清单。无需在 NAS 或控制机安装 Nix。

   ```sh
   sha256sum -c SHA256SUMS
   bash deploy.sh --install <VM-IP>
   ```

3. 比对控制台指纹，输入临时密码，核对磁盘清单和地址后按提示确认。只读预检用
   `--check`，省略操作也只预检。写入前再次检查环境和签名，全新安装还会确认两盘
   每个字节都为零。全盘读取可能耗时较长。写完后回读系统镜像校验，通过后才创建
   `iris-data`。断线或失败时先检查两块盘，保留原盘并换一块全新的系统盘再试。

4. 出现安装完成提示后，在虚拟机里执行 `sudo poweroff`。弹出 ISO，改为从系统盘启动。
   在虚拟机显示器里为 `zzy` 设置本地管理密码，然后登录。首次设置完成前限制控制台访问。
   该密码与 ISO 的临时密码相互独立。正式系统禁止 SSH 密码登录和 root 远程登录。
   可在构建前将管理公钥加入 `vars/default.nix` 的 `mainSshAuthorizedKeys`，
   或通过控制台配置 `~/.ssh/authorized_keys`。重装后重新核对主机指纹。

## 验收

在客户机检查主机名、系统盘扩容、数据盘挂载及缓存服务。记下正式系统的 DHCP 地址。

```sh
hostname
lsblk -f
df -h / /data
findmnt -M /data
systemctl --failed
ip -br -4 addr
```

在 UV 或 T430 访问 `http://<VM-IP>:8100/nix-cache-info`，应返回 `StoreDir: /nix/store`。
Nginx 只向回环和 RFC 1918 私网开放缓存路径的读取。缓存目录是 `/data/nix-cache`。
未挂载数据盘时缓存不提供服务。不要将端口映射到公网。初装的缓存为空，签名密钥、
UV 自动发布和 T430 信任配置另行管理，勿关闭 Nix 签名检查。

## 换 NAS 或恢复

1. 另存完整源码和 `flake.lock`，备份需要保留的密钥及其他系统盘状态。
   旧虚拟机关机后，导出数据盘及其依赖的完整镜像链，异机备份并验证副本。
2. 在新 NAS 上创建空系统盘，第二块盘接入已备份的**数据盘副本**。必须为整盘
   ext4，卷标 `iris-data`，不要让两台客户机同时写同一块盘。
3. 启动官方 ISO，按前面的步骤设置临时密码。把安装参数替换为 `--reuse-data`。
   此操作只写新系统盘，保留原数据盘。没有旧数据时用两块空盘执行 `--install`。

   ```sh
   nix run --no-update-lock-file .#deploy-infrared -- --reuse-data <VM-IP>
   ```

4. 启动新系统，检查 `/data` 的业务文件和服务。确认恢复成功前保留原盘及备份。
   仓库更新后，可在已提交所需文件的仓库根目录重新生成配置归档和离线包。
   将归档和输出目录的实际内容复制到备份介质。

   ```sh
   git archive --prefix=iris-nix/ --format=tar.gz -o result-iris-nix.tar.gz HEAD
   nix build --no-update-lock-file .#deploy-infrared.offline --out-link result-infrared-offline
   ```

   将新版归档保存为 `iris-nix.tar.gz`，分版本保存对应校验值。要恢复完全相同的镜像字节，
   需保留已校验的离线包。源码归档用于按相同配置重建，启动分区等细节可能改变。
