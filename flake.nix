{
  # flake.nix — 声明输入依赖与输出路由的 Flake 入口文件。
  #
  #     ________  _________    _   _______  __
  #    /  _/ __ \/  _/ ___/   / | / /  _/ |/ /
  #    / // /_/ // / \__ \   /  |/ // / |   /
  #  _/ // _, _// / ___/ /  / /|  // / /   |
  # /___/_/ |_/___//____/  /_/ |_/___//_/|_|
  #
  # I.R.I.S NIX — 声明式系统配置入口

  # 仓库元数据描述（供 nix flake metadata / show 展示）
  description = "iris-nix: declarative configuration for the I.R.I.S. multi-device system";

  # ==========================================
  # 1. 输出路由（解耦至独立目录）
  # ==========================================

  # 将全部构建输出（nixosConfigurations 等）委托给 ./outputs/default.nix 统一组装
  outputs = inputs: import ./outputs inputs;

  # ==========================================
  # 2. 基础包源与上游仓库（纯 URL 声明）
  # ==========================================

  inputs = {
    # ------------------------------------------
    # 2.1 官方软件源（多分支并存）
    # ------------------------------------------

    # --- 主软件源：滚动更新版（nixos-unstable） ---
    # 软件版本较新，作为系统默认基准源
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # --- 备用软件源：稳定版（nixos-26.11） ---
    # 用于个别软件在滚动版出故障时临时降级使用
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.11";

    # --- 前沿开发源（master） ---
    # 上游最新提交分支，软件最新但经常缺少现成成品包，需要本机从头编译
    nixpkgs-master.url = "github:nixos/nixpkgs/master";

    # --- 苹果系统软件源（nixpkgs-unstable） ---
    # 专门供 macOS（nix-darwin）设备使用的滚动更新源
    nixpkgs-darwin.url = "github:nixos/nixpkgs/nixpkgs-unstable";

    # ------------------------------------------
    # 2.2 AI 编码与智能体工具源
    # ------------------------------------------

    # --- 终端 AI 编程智能体仓库（llm-agents.nix） ---
    # 每日自动打包最新的 Claude Code、Codex、OpenCode 等终端编程 Agent
    llm-agents.url = "github:numtide/llm-agents.nix";

    # ------------------------------------------
    # 2.3 模块组织、用户配置与多机部署工具
    # ------------------------------------------

    # 服务密钥沿用上游 agenix 模块。命令行工具 ragenix 来自本仓库锁定的 nixpkgs。
    agenix = {
      url = "github:ryantm/agenix/0.18.0";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    # 新克隆默认不需要私库权限。私有构建只传入指定版本的服务密文。
    mysecrets = {
      url = "path:./secrets/empty";
      flake = false;
    };

    # --- iris-uv 与离线安装器共用相同版本的分区和持久化模块 ---
    preservation.url = "github:nix-community/preservation";
    disko = {
      url = "github:nix-community/disko/v1.13.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # --- 提交前检查（Git hooks） ---
    # 与系统共用 nixpkgs，检查规则集中在 outputs/default.nix。
    pre-commit-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # --- 自动目录扫描工具（haumea） ---
    # 用来自动读取子文件夹里的每台主机与虚拟机配置文件，省去手写 import
    haumea = {
      url = "github:nix-community/haumea/v0.2.2";
      # 复用主软件源 nixpkgs，避免重复下载两套仓库索引
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # --- 游戏启动器共享的 Nixpak 沙箱 ---
    nixpak = {
      url = "github:nixpak/nixpak";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # --- 多机与虚拟机批量部署工具（colmena） ---
    # 用来从主力机一键向局域网服务器和各台虚拟机同步推送配置
    colmena = {
      url = "github:nix-community/colmena";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # --- 用户级环境与配置文件管理器（home-manager） ---
    # 用来声明式管理用户目录下的 dotfiles（如 kitty、neovim、niri、mpd/ncmpcpp 配置）
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
