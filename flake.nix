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
    # NixOS 稳定版主软件包源（当前锁定 26.11 分支，作为系统默认基准版本）
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };
}
