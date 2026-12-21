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
  # 将上游 OpenCode V2 的 opencode2 可执行文件链接为常用命令 opencode。
  opencode = pkgs.linkFarm "opencode" [
    {
      name = "bin/opencode";
      path = "${agentPackages.opencode2}/bin/opencode2";
    }
  ];

  # 仓库专用会话，按需打开三个终端，保留 Herdr 的个人默认配置。
  deskConfig = pkgs.writeText "iris-desk.toml" ''
    onboarding = false

    [theme]
    name = "gruvbox"

    [[keys.command]]
    key = "prefix+alt+c"
    type = "pane"
    command = "cd ~/iris-nix && exec codex"

    [[keys.command]]
    key = "prefix+alt+o"
    type = "pane"
    command = "cd ~/iris-nix && exec opencode"

    [[keys.command]]
    key = "prefix+alt+a"
    type = "pane"
    command = "cd ~/iris-nix && exec agy"
  '';
  desk = pkgs.writeShellApplication {
    name = "iris-desk";
    runtimeInputs = [ pkgs.herdr ];
    text = ''
      cd "$HOME/iris-nix"
      export HERDR_CONFIG_PATH=${deskConfig}
      exec herdr --session iris-nix
    '';
  };
in
{
  # ==========================================
  # 2. 用户级终端软件包安装清单
  # ==========================================

  home.packages = [
    pkgs.herdr
    desk
    agentPackages.codex
    opencode
    # --- Google Antigravity 纯终端 TUI 客户端（安装后执行命令为 agy） ---
    agentPackages.antigravity-cli
  ];
}
