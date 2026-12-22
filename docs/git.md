# 用 Git 保存和验证 IRIS 配置

在 T430 的 `~/iris-nix` 维护配置。5090 当前使用同步过去的文件副本，不含 Git 历史。
需要在其他机器恢复时，使用已推送并验证过的提交。Niri 热加载依赖 `~/iris-nix` 路径。

## 哪些文件要保存

- 系统和用户入口、硬件配置、Niri 的 KDL、安装器源码、两个 `flake.lock` 都要跟踪。
  修改了某台主机的导入时，把它引用的新文件放进同一次提交。
- Mihomo 仅保存生成器、策略和 `sources.example.yaml`。私有订阅、生成的配置、SSH 私钥、
  登录密码和 Sunshine 配对数据保存在仓库之外，单独备份。
- `result` 链接和 ISO 可重新构建。正式重装 5090 会重建两块盘，先把个人资料和私有配置备份到其他设备。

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
