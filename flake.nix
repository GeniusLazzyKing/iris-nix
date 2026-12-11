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

    # --- 自动目录扫描工具（haumea） ---
    # 用来自动读取子文件夹里的每台主机与虚拟机配置文件，省去手写 import
    haumea = {
      url = "github:nix-community/haumea/v0.2.2";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # --- 多机与虚拟机批量部署工具（colmena） ---
    # 用来从主力机一键向局域网服务器和各台虚拟机同步推送配置
    colmena = {
      url = "github:nix-community/colmena";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
