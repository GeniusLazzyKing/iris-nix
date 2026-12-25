# 用 Git 保存和验证 IRIS 配置

Crimson 和 UV 都在 `~/iris-nix` 维护独立的 Git 工作树，远端为
[GeniusLazzyKing/iris-nix](https://github.com/GeniusLazzyKing/iris-nix) 的 `master` 分支。
新机器恢复时使用已推送并验证过的提交。Niri 和 Waybar 都从 `~/iris-nix` 链接配置。

## 双机交接

1. 在原机器核对工作区和暂存区，按用户要求完成提交、推送。记录
   `git rev-parse HEAD` 的结果。另一台机器只能从远端取得已推送的内容。
2. 在接手的机器运行下列命令。抓取远端记录不会替换工作树文件。

   ```sh
   cd ~/iris-nix
   git status -sb
   git diff --stat
   git diff --cached --stat
   git fetch origin master
   git rev-list --left-right --count HEAD...origin/master
   git diff --name-status HEAD origin/master
   ```

3. 左侧是仅本地有的提交数，右侧是仅远端有的提交数。若都是零，核对工作树即可。
   有本地改动或分叉时先比较并保留现场。只有工作树干净、分支可快进且确认需要更新时，才执行
   `git merge --ff-only origin/master`。涉及 Niri 配置时，先按[仓库指南](../AGENTS.md#命令风险)
   在临时副本里验证目标版本。避免覆盖另一台机器的工作目录或复制其 `.git`。
4. 在新机器上阅读[当前交接](../iris/handoff.md)，从 `iris-desk` 进入 Codex。
   提交身份、GitHub 写权限和 Codex 登录分别由各机维护，不能通过同步仓库传递。

## 哪些文件要保存

- 系统和用户入口、硬件配置、Niri 的 KDL、安装器源码、两个 `flake.lock` 都要跟踪。
  修改了某台主机的导入时，把它引用的新文件放进同一次提交。
- Mihomo 仅保存生成器、策略和 `sources.example.yaml`。私有订阅、生成的配置、SSH 私钥、
  登录密码和 Sunshine 配对数据保存在仓库之外，单独备份。
- `result` 链接和 ISO 可重新构建。正式重装 5090 会重建两块盘，先把个人资料和私有配置备份到其他设备。

## 恢复 UV 本机推理

恢复前核对所选版本包含
[UV 主机入口](../hosts/iris-uv/default.nix)、[容器模块](../modules/nixos/desktop/containers.nix)、
[NVIDIA 配置](../hosts/iris-uv/hardware-nvidia.nix)和[持久挂载](../hosts/iris-uv/preservation.nix)。
重装前另存 `~/src/Basalt/` 和 `~/models/Qwen4-35B-A3B-NVFP4.basalt`。备份时保留权限和符号链接。
构建目录 `image/` 内含完整的运行库，`data/` 内含本机配置，用户服务原件在
`~/src/Basalt/llama-swap.service`。原始发行包和 cuBLAS 归档的校验值在 `upstream/SHA256SUMS`。
SSD 上的持久挂载可跨重启保留文件，重装清盘仍需外部备份。

恢复到相同账号和路径后，先确认 UV 已应用包含上述文件的系统配置，并核对 `~/src`、`~/models`、
`~/.local/share/containers` 和 `~/.config/systemd/user` 均已挂载。以下命令由 UV 普通用户执行。

```sh
cd ~/src/Basalt
printf '%s\n' '09bc931b1a7b8e2544fcc2b9d8c567f72e778fd4b4cbad0d7c21f7a74e3d07c0  ../../models/Qwen4-35B-A3B-NVFP4.basalt' | sha256sum -c -
podman build --pull=never --network=none -t localhost/basalt:0.11.0 ./image
./run-qwen4 doctor
./run-qwen4 config check /data/basalt_config.json
llama-swap -config ./llama-swap.yaml -validate
```

每步成功后再继续。已有同名用户服务时先比较内容，以免覆盖本机改动。以下命令仅用于首次恢复。

```sh
install -m 0600 llama-swap.service ~/.config/systemd/user/llama-swap.service
systemctl --user daemon-reload
systemctl --user enable --now llama-swap.service
curl -fsS http://127.0.0.1:63081/v1/models
```

模型列表中应有 `qwen4`。空闲时显示 `unloaded` 属正常现象。首条对话才加载模型。
可用 `ss -ltn '( sport = :63081 or sport = :65002 )'` 核对本机地址，
用 `journalctl --user -u llama-swap.service` 检查启动失败原因。

## 恢复桌面登录

T430 的主机名为 `iris-crimson`，构建目标仍是 `crimson-niri`，私库收件人仍是 `crimson`。
5090 的主机名为 `iris-uv`，构建目标是 `uv-niri`。用旧主机名访问 T430 的客户端需要改用新名称或 IP。

两台桌面在 TTY1 使用 [tuigreet 登录页](../modules/nixos/desktop.nix)，显示 24 小时时钟、
与壁纸同色的米色棱镜、I.R.I.S 和本机主机名，底部保留快捷键。手动输入用户名和密码。
Gruvbox 色板由内核启动参数设置，重启后对所有文字控制台生效。
认证通过后运行 Home Manager 生成的 `~/.wayland-session`，由它启动 `niri-session`。
重新登录时会先结束同一用户已有的 Niri 会话。5090 的 Sunshine 在 Niri 就绪后才能串流。

开机时先显示正常的启动信息。greetd 的登录会话等待 systemd 完成启动，随后清屏并在 TTY1
显示登录页。系统已就绪时直接显示。系统降级、查询失败或等待达到 10 秒时也会继续，
避免网络故障长时间挡住本地登录。超时后仍可能有晚到的消息写上屏幕。

重启进入新一代后，`/proc/cmdline` 中应不再有 `console=tty5`。TTY5 恢复为普通终端。
按 `Ctrl+Alt+F2` 进入备用文字控制台，按 `Ctrl+Alt+F1` 返回登录页或桌面。
用 `journalctl -b` 查看完整启动日志，`journalctl -b -u greetd` 查看登录服务记录。

若登录后又回到登录页，在备用文字控制台登录后检查
`test -x ~/.wayland-session`、`systemctl status greetd home-manager-zzy` 和
`journalctl --user -b -u niri`。首次部署前若已有手写的 `~/.wayland-session`，先备份到其他位置。

## 恢复 Niri 和 Waybar

两台桌面都从 `~/iris-nix/home/linux/gui/niri/conf/` 加载工作区、窗口规则和快捷键。
显示输出单独放在 `hosts/<主机目录>/niri-hardware.kdl`。先把仓库放到上述位置，再激活系统。
在正在使用的桌面上更新 KDL 时，先用临时副本执行 `niri validate -c <副本入口>`。

Home Manager 把 `~/.config/waybar` 链接到 `home/linux/gui/waybar/conf/`，由 Niri 启动一次。
首次迁移前，用 `ls -ld ~/.config/waybar` 检查旧配置。若仍指向手动部署的 Mechabar，
先把旧链接移到备份目录并保留它指向的文件，避免 Home Manager 遇到同名链接时中断激活。

Home Manager 同时安装 [iris-launcher](../home/linux/gui/base/iris-launcher/)。
按 `Mod+D` 在屏幕顶边打开应用列表，输入名称搜索，方向键或 `Tab` 选择，回车或点击启动。
按 `Esc` 或再次按 `Mod+D` 关闭，Waybar 恢复显示。电源菜单继续调用 Fuzzel。
启动器的样式和棱镜图标随包构建，更新后需要重新构建并切换系统。

按 `Super+1/2/3/4/0`
分别进入终端、浏览器、通讯、娱乐和其他工作区。Moonlight 和 Steam 进入娱乐工作区。
网络和蓝牙工具在当前工作区浮动。Steam 好友列表浮动，带数字游戏 ID 的 Steam 游戏自动全屏，
可用 `Super+Shift+F` 切换。

这里保留了
[Mechabar](https://github.com/sejjy/mechabar/tree/bb6658e508065c1def5ebf640e600431df07af2e)
的模块和脚本结构，许可见 [MIT 原文](../home/linux/gui/waybar/LICENSE)。
恢复时不需要另外克隆上游。修改模块后可用 `pkill -USR2 -u "$USER" -x waybar` 重载当前用户的状态栏。

两台桌面均用 iwd 和 impala。安装后文本系统仍用 NetworkManager。
首次从文本系统切换到桌面时，建议接网线并确认有本机登录方式。原来的 Wi-Fi 配置不会自动导入 iwd。
无线连接可从状态栏打开 impala 配置，凭据留在本机。5090 重启时保留 `/var/lib/iwd`。

## 提交前检查

在仓库根目录运行。按文件名选择要暂存的改动，逐项查看差异，特别留意新增文件和示例中的真实凭据。

```sh
git status --short --branch --untracked-files=all
git diff --check
git diff --cached --check
git diff --cached --stat
git diff --cached
```

`git add -N` 只登记新增意图。以 `git diff --cached` 检查下一次提交实际包含的内容。
新文件被忽略时，用 `git check-ignore -v -- 路径` 定位规则。

## 从一次提交验证恢复

本地提交后，在仓库根目录执行下列命令。临时克隆只使用已提交的内容，可发现构建依赖了工作区里的遗漏文件。
这些命令只构建，不切换系统、不写安装盘。

```sh
(
  set -eu
  check_dir=$(mktemp -d)
  echo "$check_dir"
  git clone --quiet --no-local . "$check_dir/iris-nix"
  cd "$check_dir/iris-nix"
  git rev-parse HEAD
  nix build --no-link --no-update-lock-file --print-out-paths \
    .#checks.x86_64-linux.pre-commit-check \
    .#nixosConfigurations.crimson-niri.config.system.build.toplevel \
    .#nixosConfigurations.uv-niri.config.system.build.toplevel \
    ./nixos-installer#nixosConfigurations.uv.config.system.build.toplevel
  git status --short
)
```

安装介质的构建和校验见[离线安装器](../nixos-installer/README.md)。
推送后比较 `git rev-parse HEAD` 与 `git ls-remote origin refs/heads/master` 返回的提交编号。
两者一致后，其他机器才能从该远端分支取回这一版。
