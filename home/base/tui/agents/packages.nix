# =============================================================================
# I.R.I.S NIX — 终端 AI 编程智能体套件（纯 TUI 模式）
# =============================================================================
#
# 文件用途:
#   从上游 numtide/llm-agents.nix 仓库引入纯命令行（TUI）AI 编程智能体，
#   避免拉取重型桌面端依赖，保持极简终端工作流。
#
# 系统定位:
#   属于跨平台终端交互模块（home/base/tui/agents/packages.nix），
#   由同级 default.nix 导出，经 home/base/tui/default.nix 挂载至角色清单。
#
# =============================================================================

{
  pkgs,
  llm-agents,
  ...
}:

let
  # ==========================================
  # 1. 架构包源映射（let 局部变量定义）
  # ==========================================

  # --- 提取当前设备 CPU 架构对应的预编译 Agent 软件包集合 ---
  # pkgs.stdenv.hostPlatform.system 会自动求值为 "x86_64-linux" 等目标架构
  agentPackages = llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  # ==========================================
  # 2. 用户级终端软件包安装清单
  # ==========================================

  home.packages = [
    agentPackages.codex
    # --- Google Antigravity 纯终端 TUI 客户端（安装后执行命令为 agy） ---
    agentPackages.antigravity-cli
  ];
}
