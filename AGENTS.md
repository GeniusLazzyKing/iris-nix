# 仓库智能体指南

本仓库用 NixOS 和 Home Manager 管理 ThinkPad
T430（`iris-crimson`）和台式机（`iris-uv`）。三位智能体统一用中文交流。
新会话先读[双机交接](./iris/handoff.md)。在 UV 工作时，本机系统构建目标为 `uv-niri`。

开工前先告诉用户准备怎么做、谁负责、预计改哪些文件、可能影响什么、如何验证。只读核对后，动手前给出[参考仓库](https://github.com/ryan4yin/nix-config)的对应文件、现有方案、本机差异及保留理由。范围变化时先说明。用户要求先讨论时只做只读分析。

## 改动放在哪里

- `flake.nix` 定义输入，`outputs/default.nix` 汇总输出，`outputs/x86_64-linux/src/` 下的
  `iris-crimson.nix` 和 `iris-uv.nix` 分别组装两台主机。
- `modules/` 放系统模块，`home/` 放 Home Manager 模块，`lib/nixosSystem.nix` 将两者接入同一套配置。
- `hosts/iris-crimson/` 和 `hosts/iris-uv/` 放各自的硬件和系统设置，`home/hosts/linux/`
  下的同名文件启用用户模块。可复用逻辑放回公共模块。
- `vars/` 和 `lib/` 提供共享变量与函数。优先复用 `myvars`、`mylib.relativeToRoot`。已有
  `mylib.scanPaths ./.` 的目录不要重复导入或放临时子目录。
- Niri 公共配置放在 `home/linux/gui/niri/conf/`，显示器配置单独放在
  对应主机目录的 `niri-hardware.kdl`。这些文件会热加载，修改前先看下文的命令风险。
- 三个客户端和 Herdr 的软件包及工位入口由 `home/base/tui/agents/packages.nix` 管理。

## 命令与平台

- 在 `~/iris-nix` 先运行 `git status -sb` 和
  `git diff --stat`，再检查相关差异与未跟踪文件。保留已有改动。
- 两台主机均为 `x86_64-linux`。主机 `iris-crimson` 的 Flake 输出为 `crimson-niri`，
  `iris-uv` 的输出为 `uv-niri`。根目录 Justfile 提供 mihomo-gen，安装镜像见
  [安装器](./nixos-installer/README.md)。按需用 `nix develop` 进入开发环境。
- Home Manager 激活工位配置后，用 `iris-desk` 进入 Herdr 的 `iris-nix`
  会话。缺少面板时，先按 Ctrl+B，再按 Alt+C、Alt+O 或 Alt+A 分别启动 Codex、OpenCode 或 agy。Ctrl+B 后按 Q 仅分离会话。

## 验证

- 只改文档时，对改动文件运行 `prettier --check <文件>` 和
  `git diff --check`。单独检查未跟踪文件，可跳过 Nix 构建。
- Nix 文件用 `nixfmt`，行宽为 100。按影响运行
  `nix build .#checks.x86_64-linux.pre-commit-check --no-link --no-update-lock-file`。
- 验证 UV 系统构建用
  `nix build .#nixosConfigurations.uv-niri.config.system.build.toplevel --no-link --no-update-lock-file`。
  验证 T430 时将输出改为 `crimson-niri`。编译按[设备分工](./iris/iris-uv.md#分工)放在 UV。
  构建成功不代表已经切换系统。
- 收尾复查差异和工作区状态。说明各自完成的工作、验证结果、未验证项和生效范围。失败或受阻时列出命令与原因。

## Nix 编写约定

- 每次先查参考仓库的同类文件、上级导入和主机入口。逐项对齐相对路径、文件拆分、导入顺序、参数传递、选项、默认值、条件合并和链接方式。找不到现成方案时说明查过哪里，再参考相邻模块和上游项目。无法访问时明确告知。
- 保留 `iris-nix` 仓库名、本机硬件、账号、网络、主题、快捷键和输入法。版本以本仓库的 `flake.lock`
  为准。保留 `niri-session`、Waybar、Fuzzel、Dunst 和 awww，不随参考实现引入额外桌面组件或服务。
- 文件名用 `kebab-case.nix`。复用属性优先用 `inherit (...)`，条件配置用 `lib.mkIf`、`lib.optional`
  或 `lib.optionals`。为选项写清用途，默认值用 `lib.mkDefault`，必要时才用 `lib.mkForce`。
- 中文注释跟随相邻文件。Nix 用 `#` 和 `I.R.I.S NIX — 名称`，KDL 用 `//` 和
  `I.R.I.S NIRI`。沿用等号横幅，按需说明文件用途和系统定位。长文件沿用编号分节，短入口保持简洁。

## AI 协作说明

开工时公开分工，结束时说明谁查阅、谁修改、谁复核。只报告实际参与者和实际运行的检查。向其他项目贡献时，按目标仓库的要求披露 AI 协助情况。

## 安全

登录时提醒用户并弹出本机 Kitty 登录窗口，由用户输入凭据。不要读取、转发或提交凭据。只向协作者提供必要的脱敏内容。权限受限时说明具体操作和原因，不代答授权或全局放行。

密钥工具及说明见 [secrets/README.md](./secrets/README.md)。服务密钥和 Mihomo 订阅密文保存在独立私库
`~/codes/iris-secrets`，公开仓库只保存代码。测试一律用临时身份和虚构数据。

## 临时解决方案

临时兼容措施要写明原因、适用范围和移除条件。当前 OpenCode V2 用 `pkgs.linkFarm` 将 `opencode2`
映射为 `opencode`。上游包直接提供同名命令后，先核对入口再移除映射。

## 命令风险

- `mkOutOfStoreSymlink`
  使 Niri 配置保存后即可影响当前桌面。先告知用户，在临时目录按实际链接布局准备完整副本，用
  `niri validate -c <副本入口>` 校验。新增 `include` 前确认目标链接已生效。由一人落盘后运行
  `niri validate`，异常时只撤回本次编辑。
- 未经用户明确要求，不更新依赖、切换系统、激活 Home
  Manager、改全局环境、安装到个人 profile、启停服务或清理历史代。优先声明式配置，只清理自己创建的临时文件。
- 暂存、提交和推送分别按用户明确要求执行。不得覆盖未提交改动或顺手整理无关文件。

## 任务分工与技能

三人都在 Herdr 的 `iris-nix`
可见面板工作。先核对目录、面板、任务与输入状态。不要向忙碌、等待确认或有未发送文本的面板注入指令。工位不可用时先说明并恢复，不另开隐藏代理或后台替身，不让对话分支重复执行任务。

- Codex 直接在面板派单，写清目标、路径、权限、验收条件和回复长度。默认只读，同一文件同时只由一人写入。遇到并发改动先核对。Codex 负责核查原文、整合差异并亲自验证。
- OpenCode 优先用规划模式查跨文件引用和上游方案，只返回关键路径、行号与差异。
- agy 优先用低推理档复核小段配置、边界条件和遗漏。简单任务由一人完成，其余待命。限制重复检索和输出长度，保留必要验证。

## 相关仓库

- [ryan4yin/nix-config](https://github.com/ryan4yin/nix-config) 提供架构参考。本指南沿用其
  [AGENTS.md](https://github.com/ryan4yin/nix-config/blob/main/AGENTS.md) 的章节顺序。
- [numtide/llm-agents.nix](https://github.com/numtide/llm-agents.nix) 提供智能体软件包。

## 更多背景

- [Git 版本管理与恢复验证](./docs/git.md)
- [Nix 语法与命令速查](./docs/nix-notes.md)
- [本机系统入口](./outputs/x86_64-linux/src/iris-crimson.nix)、[用户入口](./home/hosts/linux/iris-crimson.nix)、[工位配置](./home/base/tui/agents/packages.nix)
- [部署履历和验证记录](./docs/deployment-history.md)与[项目待办](./iris/TODO.md)
- 阶段结束时简短更新本条和[交接](./iris/handoff.md)。2026-12-26 核对了 Crimson 第 67 代、
  UV 第 32 代和 UV 的 Codex 工位。两台独立维护工作树，切换机器前先核对 Git 状态。
  两台均由 [Dunst](./home/linux/gui/base/dunst.nix) 接收桌面通知，使用 Gruvbox 配色。
  两台共用的 [Zathura 配置](./home/linux/gui/base/zathurarc)已隐藏标题栏，保留底部状态栏。
  两台的 [Qt 控件主题](./iris/handoff.md#两台的-qt-主题)使用 Kvantum，切换后需重新登录。
  两台按 `Mod+Return` 显隐 Kitty 浮层，按 `Mod+Shift+Return` 新开无标题栏的
  [Foot 终端](./iris/handoff.md#两台的-foot)。Kitty 用 Fish，Foot 和系统登录用 Bash，提示符各自配置。
  仅 UV 由 Home Manager 提供[微信和 QQ](./iris/handoff.md#uv-的微信和-qq)。
  [iris-infrared](./nixos-installer/infrared/README.md) 已由 NAS 的系统 libvirt 管理，输出为
  `infrared`。安装只面向虚拟机内的官方 ISO，禁止把 NAS 管理地址或物理盘当作目标。
  NAS 的个人目录已迁至[第 2 卷](./iris/handoff.md#nas-其他存储卷)。第 1、3、4 卷有读错记录。
  [第 3 卷过渡部署](./iris/handoff.md#nas-第-3-卷过渡部署)只放可重建的系统和缓存。保留 UV 恢复包。
  缓存服务已启用，[长期签名和自动发布](./iris/TODO.md#存储与构建)仍待配置。
  UV 本地提交 `e3235ac`
  已补齐桌面与 Infrared 模块。重启前先核对[浏览器和终端历史持久化](./iris/TODO.md#nixos-核查与修复)。
  两套公开系统均默认使用 `secrets/empty/`，验证新克隆无需私库。
  不要从 Fuzzel 另启 Sunshine，以免绕过 Nix 配置。恢复推理环境前先备份 SSD 上的本机文件。
