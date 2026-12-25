# 从 UV 接手 I.R.I.S

2026-12-26 在两台机器上核对。**先看当前主机和工作树，再决定在哪台修改。**
本次交接把 Crimson 上的配置和项目记录带到 UV，不迁移聊天记录、登录状态或模型文件。
旧的核心选型笔记写于模型安装之前，不能用来判断当前进度。

## 开始工作

在 UV 的 Kitty 里运行 `iris-desk`。进入 Herdr 的 `iris-nix` 会话后，若缺少 Codex 面板，
先按 `Ctrl+B`，再按 `Alt+C`。只用 Codex 时也可以在 `~/iris-nix` 里直接运行 `codex`。
两种入口选一个即可。先读[仓库指南](../AGENTS.md)，再核对以下信息。

```sh
cd ~/iris-nix
git status -sb
git diff --stat
git diff --cached --stat
hostname
git log -1 --oneline --decorate
readlink /nix/var/nix/profiles/system
readlink -f /run/current-system
readlink -f /run/booted-system
```

| 主机                              | Flake 输出     | 本次开机 | 当前已切换 | 主要用途                              |
| --------------------------------- | -------------- | -------- | ---------- | ------------------------------------- |
| [iris-uv](./iris-uv.md)           | `uv-niri`      | 第 22 代 | 第 24 代   | 本地 Codex、编译、RTX 5090 推理和串流 |
| [iris-crimson](./iris-crimson.md) | `crimson-niri` | 第 55 代 | 第 60 代   | 移动维护、核对结果和远程访问          |

两边的 `~/iris-nix` 各有工作树。切换机器前先核对 `origin/master`，同一批改动只在一台上写。
提交、推送或启用系统配置要按当次授权执行。拉取前注意 Niri 和 Waybar 的链接，
详见[双机交接](../docs/git.md#双机交接)。构建放在 UV，自动远程构建尚未接通。

## 已经能用什么

- UV 已核对 `codex`、`herdr`、`iris-desk` 和 Codex 登录状态。`~/iris-nix` 与 `~/.codex`
  分别挂载在持久盘上。GitHub 写权限与 Codex 登录分开验证。
- 两台共用 Niri、Waybar、qutebrowser、MPD、ncmpcpp、Musicfox 和终端工具。
  Eza 和 Lazygit 的缩写由 Bash 提供。Newsboat 的订阅和 NeoMutt 的账号由各机维护。
  UV 独立运行 Mihomo，SSH 和 Tailscale 可用。订阅与密钥按[密钥说明](../secrets/README.md)管理。
- UV 上的 `llama-swap.service` 已运行。本机入口 `http://127.0.0.1:63081/v1/models`
  能列出 `qwen4`。Qwen4-35B-A3B NVFP4 使用 Basalt，保留 1,048,576 token 上限与默认思考。
  [百万输入联测](../docs/reference-differences.md#1m-连续对话)用的是临时实例和合成录音。
  约 0.9 秒的开口时间仅对应接近上限的四次热机追问，缓存失效后整段重读约需 70 秒。
- Qwen3-ASR-1.7B 和 VoxCPM2 分别由 `iris-hear`、`iris-say` 调用，`iris-voice --iris`
  可共用语音进程。重装前另存 `~/models`、`~/src`、`~/.local/bin` 和用户服务，
  包括私人参考音。仅克隆 Git 仓库无法恢复这些内容。参见[推理恢复](../docs/git.md#恢复-uv-本机推理)。

## 接着做什么

1. 先听用户这次的目标。没有继续上轮测试的授权时，保留运行中的模型、桌面与网络。
   需要优化大脑时，先看缓存复用、首句耗时及显存和内存占用，保留 1M、默认思考和回答质量。
   语音模型优化暂缓，优先保证中文自然度。
2. 下次计划内重启后检查 UV 的持久挂载、Mihomo、推理入口和桌面。检查 Niri 显存时区分登录后
   的初始占用与长时间使用后的占用。两台最近一次切换都还没有同代冷启动记录。
3. 真实麦克风、扬声器、全双工、长期记忆和专用 Agent 还没有完成。
   动手前读[设计约定](./README.md)和[待办清单](./TODO.md)。不要给她预设性格或称呼。
   对话历史由测试程序传入，长上下文不能代替长期记忆。
