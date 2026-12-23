# IRIS 密钥与订阅

从 `~/iris-nix` 运行 `nix run .#secrets -- --help`。无需先切换系统。以下命令以 T430 为管理机。
公开构建默认使用 `secrets/empty/`，无需私库权限。保留其中的 `.gitkeep`，以便新克隆包含此目录。
`~/codes/iris-secrets` 是独立的本地 Git 仓库，工具不会自动提交或上传。

| 内容          | 存储与使用方式                                                                                                                |
| ------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| 服务密钥      | 私库 `desktop/*.age`，由 ragenix 编辑。私有系统激活时由 agenix 解密到 `/run/agenix/<名称>`，默认只允许 root 读取。            |
| Mihomo 私有源 | 私库 `dotfiles/mihomo/sources.yaml.age`，由 age 加密。恢复到 `~/.config/mihomo/sources.yaml` 后在本机生成配置，无需重建系统。 |
| 管理员身份    | T430 的 `~/.ssh/iris-age.key`，仅供当前用户编辑和备份，独立于 SSH 登录。                                                      |
| 主机身份      | 使用已有 SSH 主机密钥。iris-crimson 从 `/etc/ssh` 读取，iris-uv 从 `/persistent/etc/ssh` 读取。                               |
| 离线恢复身份  | 只存于你保管的离线介质。丢失电脑后仍可解密已备份的密文。                                                                      |

参考[上游两类文件的划分](https://github.com/ryan4yin/nix-config/blob/43ff25c795ab756587ece6133704e50ce1377355/secrets/README.md#L24-L45)。
两台桌面共享同一组接收者。每个登记的身份都可独立解密服务密钥和订阅，登记前核对公钥来源。
这里不授予 SSH 登录、sudo 或节点管理权限。

T430 的系统主机名改为 `iris-crimson` 后，私库仍用 `crimson` 登记收件人，
构建目标仍为 `crimson-niri`。仅改主机名无需重新登记或重新加密。

## 用已有的口令加密恢复密钥找回订阅

适用于盘上已有 `iris-recovery/iris-recovery.agekey.age` 的情况。先取回独立私库，
再挂载移动盘，将示例中的 `/mnt/usb` 换成实际挂载点。跳过下方的初始化步骤。

```sh
cd ~/iris-nix
nix run .#secrets -- restore -i /mnt/usb/iris-recovery/iris-recovery.agekey.age
nix shell --inputs-from . nixpkgs#just nixpkgs#nushell -c just mihomo-gen
```

在终端按提示输入恢复口令。age 可直接使用带口令的身份文件，无需导出明文私钥。
如果现有的 `~/.config/mihomo/sources.yaml` 内容不同，工具会拒绝覆盖。
恢复和生成配置都不会重启服务。
私库只保存订阅时，给新管理员换钥的 `rekey -i` 也可使用同一个 `.agekey.age` 文件。
请把口令与移动盘分开保管，另存一份加密恢复文件到独立的安全介质。
同目录的 `iris-recovery.pub` 只能用于加密，无法解密订阅。

## 只做一次的初始化

1. 插入自己保管的加密移动盘，确认已挂载。将下面的 `/mnt/usb` 换成实际挂载点。
   恢复私钥文件本身没有口令，不能存到 Git、云同步目录或系统盘上。
   如果已有该恢复密钥，跳过第一条命令。

```sh
cd ~/iris-nix
nix run .#secrets -- recovery /mnt/usb
nix run .#secrets -- init /mnt/usb/iris-recovery.pub
nix run .#secrets -- enroll crimson /etc/ssh/ssh_host_ed25519_key.pub
```

2. 需要 5090 也能解密时，从已核对的 5090 获取
   `/etc/ssh/ssh_host_ed25519_key.pub` 的公钥副本，在 T430 执行
   `nix run .#secrets -- enroll iris-uv /路径/iris-uv.pub`。
   只使用以 `.pub` 结尾的公钥。若已经有密文，再执行 `nix run .#secrets -- rekey`。
3. 备份订阅后用恢复私钥做一次校验。原文件相同时可直接恢复，不同则默认拒绝覆盖。

```sh
nix run .#secrets -- backup
nix run .#secrets -- restore -i /mnt/usb/iris-recovery.agekey
```

校验成功后卸载并收好移动盘。为兼容 ragenix 和 SSH Ed25519，恢复和管理员身份使用 age X25519。
age 1.4 可能提示这类接收者不具备后量子保护。

## 保存和取回私库

每次编辑、备份或换钥后都要保存私库。先检查路径，确保只有公钥、密文和忽略规则。
本机的 Git 提交不能抵御整盘丢失，请把私库另存到独立设备或你已确认可见性为私有的仓库。

```sh
cd ~/codes/iris-secrets
git status --short --untracked-files=all
git add -- .gitignore recipients desktop dotfiles
git diff --cached --stat
git commit -m "更新 IRIS 加密备份"
```

如已有私有远端，核对后再执行 `git push -u origin main`。不要把这里的远端指向公开的 `iris-nix`。
在新机器取回时，使用 `(umask 077 && git clone <私库地址> ~/codes/iris-secrets)`，
将占位符替换为实际地址。订阅恢复只需要私库副本和一个可解密的身份。

## 日常修改 Mihomo

编辑本机的 `~/.config/mihomo/sources.yaml`，保持目录权限 0700、文件权限 0600。只备份私有源，
生成的 `config.yaml` 不需要提交。如果使用 `file` 或 `rules_from` 指向本地文件，须单独备份这些文件。

```sh
cd ~/iris-nix
nix run .#secrets -- backup
nix shell --inputs-from . nixpkgs#just nixpkgs#nushell -c just mihomo-gen
```

验证通过后，若要立刻应用，运行 `sudo systemctl restart mihomo`，网络会短暂中断。
上述步骤适用于已启用 Mihomo 的 T430。新装机器应先恢复订阅再启动服务，详见
[Mihomo 说明](../modules/nixos/desktop/networking/mihomo/README.md)。

需要恢复时，用 `nix run .#secrets -- restore`。本机身份丢失时使用上述带 `-i` 的恢复命令。
若明确要覆盖不同的现有文件，先另做备份，再为 `restore` 添加 `--replace`。恢复后重新生成配置。
在有 Just 和 Nushell 的环境里也可用 `just mihomo-backup` 和 `just mihomo-restore`。

## 管理服务密钥

```sh
cd ~/iris-nix
nix run .#secrets -- edit example
nix run .#secrets -- replace example < /安全目录/已有文件
```

任选一种方式。名称不要带 `.age`，不要把密钥写在命令行里。`edit` 使用 Neovim。
保存私库提交后，在公开仓库根目录构建。最后一个参数是私库提交号，默认取其 HEAD。

```sh
nix run .#secrets -- build crimson-niri HEAD
nix run .#secrets -- build uv-niri HEAD
```

只构建已登记且需要密钥的主机。工具打印私库版本和系统路径，供核对后在目标主机部署。
仅将已提交的 `desktop/*.age` 作为 `mysecrets` 输入，本地修改、订阅和私库历史都不会送入 Nix store。
服务模块可引用 `config.age.secrets.example.path`，不要用 `builtins.readFile` 读取明文。
普通公开构建使用空输入，不会部署私库密钥。启用依赖密钥的服务后，切换系统应使用私有构建结果。

## 换机和换钥

新主机的 SSH 主机密钥会改变。核对新公钥后在私库替换对应的 `recipients/<主机名>.pub`，
再运行 `nix run .#secrets -- rekey` 并保存私库。重新构建使用服务密钥的机器。
旧版本的密文仍能用旧密钥解开。密钥泄露后还需在服务商处撤销原令牌或更换订阅。

若 T430 管理员身份也丢失，可在新 T430 上使用恢复密钥重新授权。确保本机没有同名旧身份，
先保存私库副本，再执行以下操作。

```sh
cd ~/iris-nix
mkdir -p -m 700 ~/.ssh
nix shell --inputs-from . nixpkgs#age -c age-keygen -pq=false -o ~/.ssh/iris-age.key
nix shell --inputs-from . nixpkgs#age -c age-keygen -y ~/.ssh/iris-age.key > ~/codes/iris-secrets/recipients/admin.pub
nix run .#secrets -- rekey -i /mnt/usb/iris-recovery.agekey
```

## 测试

在临时目录生成测试身份，不需要真实订阅或密钥。

```sh
nix shell --inputs-from . nixpkgs#python3 nixpkgs#age nixpkgs#ragenix nixpkgs#openssh -c python3 -B secrets/test_manage.py
```
