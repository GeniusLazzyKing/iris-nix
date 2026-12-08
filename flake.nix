{

  # flake.nix — 声明输入依赖与输出路由的 Flake 入口文件。
  #
  #     ________  _________    _   _______  __
  #    /  _/ __ \/  _/ ___/   / | / /  _/ |/ /
  #    / // /_/ // / \__ \   /  |/ // / |   /
  #  _/ // _, _// / ___/ /  / /|  // / /   |
  # /___/_/ |_/___//____/  /_/ |_/___//_/|_|
  #
  # I.R.I.S NIX — 光谱计划 · 全节点声明式系统配置 

  description = "iris-nix: declarative configuration for the I.R.I.S. multi-device system";

  outputs = inputs: import ./outputs inputs;

  inputs = {
    # ==========================================
    # 1. 基础包源与上游仓库（纯 URL 声明）
    # ==========================================

    # NixOS 主软件包源（滚动更新，作为全仓库默认基准版本）
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    # NixOS 稳定版软件包源（用于需要高稳定性或特定依赖的组件）
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.11";
    # Nixpkgs 最前沿分支（用于提前获取尚未合入 unstable 的最新软件包）
    nixpkgs-master.url = "github:nixos/nixpkgs/master";
    # macOS 专属软件包源（独立控制 Darwin 侧包的更新节奏）
    nixpkgs-darwin.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    # 大模型 CLI 工具与终端 AI Agent 软件包集合
    llm-agents.url = "github:numtide/llm-agents.nix";

    # ==========================================
    # 2. 底层存储、引导、持久化、虚拟化与 OS 平台层
    # ==========================================

    # 声明式磁盘分区与格式化工具（用于新机装机自动划分文件系统）
    disko = {
      url = "github:nix-community/disko/v1.13.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # UEFI Secure Boot（安全启动）支持模块（自动为内核与引导镜像签名）
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # 无状态根文件系统持久化模块（每次重启重置根目录，仅保留白名单状态数据）
    preservation = {
      url = "github:nix-community/preservation";
    };

    # 声明式轻量级虚拟机（MicroVM）模块库（基于 KVM/Cloud Hypervisor/QEMU）
    microvm = {
      url = "github:microvm-nix/microvm.nix/b3d2faec8b67921d5ddbd424c52bef040f5d17d7";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # macOS 声明式系统配置与管理工具（接管系统偏好、服务与 Homebrew）
    nix-darwin = {
      url = "github:lnl7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };

    # ==========================================
    # 3. 集群编排、密钥管理、模块加载与仓库辅助层
    # ==========================================

    # 多机 NixOS 批量部署与远程管理工具（支持单机构建后分发至多节点）
    colmena = {
      url = "github:nix-community/colmena/v0.5.0";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.stable.follows = "nixpkgs-stable";
    };

    # 基于 age 的加密密钥管理模块（安全存放密码、API Key 与私钥进 Git 仓库）
    agenix = {
      url = "github:ryantm/agenix/0.18.0";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.darwin.follows = "nix-darwin";
      inputs.home-manager.follows = "home-manager";
    };

    # 目录结构自动映射与批量加载库（减少手动维护长串 imports 列表）
    haumea = {
      url = "github:nix-community/haumea/v0.2.2";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Git 提交前自动检查钩子（用于在 commit 前自动格式化代码与语法校验）
    pre-commit-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # ==========================================
    # 4. 用户层：个人环境管理、应用沙箱与输入交互
    # ==========================================

    # 用户级环境与 dotfiles 声明式管理工具（管理用户软件、Shell、编辑器配置）
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # 桌面应用安全沙箱封装库（基于 bubblewrap 限制闭源软件的文件与权限访问）
    nixpak = {
      url = "github:nixpak/nixpak";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Fcitx5 语音输入插件（支持本地/云端语音识别转文字输入）
    fcitx5-vinput = {
      url = "github:xifan2333/fcitx5-vinput/v2.5.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
