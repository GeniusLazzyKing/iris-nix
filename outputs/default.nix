# =============================================================================
# I.R.I.S NIX — Flake 输出路由模块
# =============================================================================
#
# 文件用途:
#   声明并组装 Flake 的全部构建输出（如各主机的 NixOS 系统配置入口与代码格式化器），
#   将输出逻辑与根入口的依赖声明彻底解耦。
#
# 系统定位:
#   iris-nix 仓库的构建输出子模块，由根目录 flake.nix 的 outputs 引入；
#   负责实例化多版本软件源、打包参数并分发给各设备节点。
#
# =============================================================================

{
  self,
  nixpkgs,
  pre-commit-hooks,
  ...
}@inputs:

let
  # ==========================================
  # 1. 基础工具、全局常量与通用仓库规则
  # ==========================================

  # --- 官方标准库简写 ---
  # 将 inputs.nixpkgs.lib 拎出来，本文件内可直接写 lib
  inherit (inputs.nixpkgs) lib;

  # --- 自定义工具箱与全局常量 ---
  # 导入公共路径/扫描函数库（mylib）与跨主机共享参数表（myvars）
  mylib = import ../lib { inherit lib; };
  myvars = import ../vars { inherit lib; };

  # --- 通用软件仓库许可规则 ---
  # 统一允许安装非开源（闭源）软件包，供下方多版本软件源共用
  nixpkgsConfig = {
    allowUnfree = true;
  };

  # ==========================================
  # 2. 下发参数封装（specialArgs）
  # ==========================================

  # --- 额外参数打包机 ---
  # 按设备芯片架构（system）实例化多版本软件源，并与工具箱合并下发给所有主机与模块
  genSpecialArgs =
    system:
    let
      # --- 架构专属软件源实例化 ---
      # 稳定版仓库（用于个别软件包在 unstable 出故障时临时降级）
      pkgs-stable = import inputs.nixpkgs-stable {
        inherit system;
        config = nixpkgsConfig;
      };

      # 前沿开发版仓库（用于抢先获取尚未合入 unstable 的最新软件）
      pkgs-master = import inputs.nixpkgs-master {
        inherit system;
        config = nixpkgsConfig;
      };
    in
    inputs
    // {
      # 上方 inputs // 会自动平铺展开 flake.nix 里的所有依赖项（含 llm-agents、home-manager 等）；
      # 这里额外把 inputs 整箱、自定义工具与实例化后的多版本软件源一并传下去
      inherit
        inputs
        mylib
        myvars
        nixpkgsConfig
        pkgs-stable
        pkgs-master
        ;
    };

  # --- 子目录公共材料包 ---
  # 打包各架构子文件夹都会用到的通用依赖与工具，避免重复书写
  args = {
    inherit
      inputs
      lib
      mylib
      myvars
      genSpecialArgs
      ;
  };

  # ==========================================
  # 3. 多架构主机收集与汇总
  # ==========================================

  # --- 按芯片架构导入子配置 ---
  # 往公共材料包塞入对应芯片型号，递给各架构文件夹读取主机清单
  nixosSystems = {
    x86_64-linux = import ./x86_64-linux (args // { system = "x86_64-linux"; });
    # 后续新增 ARM 架构 Linux 设备（如树莓派）时放开下方一行：
    # aarch64-linux = import ./aarch64-linux (args // { system = "aarch64-linux"; });
  };

  # --- 苹果 macOS 系统架构（预留占位） ---
  # 后续建好 outputs/aarch64-darwin/ 目录后放开以下区块即可支持 nix-darwin：
  # darwinSystems = {
  #   aarch64-darwin = import ./aarch64-darwin (args // { system = "aarch64-darwin"; });
  # };

  # --- 汇总所有激活的系统架构名称（供 formatter 等按架构生成工具） ---
  allSystems = nixosSystems; # 后续接上 macOS 后可改为：nixosSystems // darwinSystems;
  allSystemNames = builtins.attrNames allSystems;

  # --- 剥离架构外层标签 ---
  # 撕掉外层的芯片标签，将各架构交上来的结果排成一排
  nixosSystemValues = builtins.attrValues nixosSystems;

  # --- 汇总全部 NixOS 主机配置 ---
  # 逐个拆出 nixosConfigurations（空目录则用空盒子保底），全部合并为一个总盒子
  nixosConfigurations = lib.attrsets.mergeAttrsList (
    map (it: it.nixosConfigurations or { }) nixosSystemValues
  );

  # --- 跨架构输出生成辅助函数 ---
  # 自动为 allSystemNames 里的每种芯片架构生成对应的输出属性
  forAllSystems = func: (nixpkgs.lib.genAttrs allSystemNames func);
in
{
  # ==========================================
  # 1. 主机系统配置（nixosConfigurations）
  # ==========================================

  # 直接交出上方自动收集并汇总好的全部 NixOS 主机配置
  inherit nixosConfigurations;

  # 在新装系统上也能直接用 nix run .#secrets，不依赖系统已完成切换。
  packages = forAllSystems (system: {
    secrets = nixpkgs.legacyPackages.${system}.callPackage ../secrets/package.nix { };
    deploy-infrared = nixpkgs.legacyPackages.${system}.callPackage ../nixos-installer/infrared {
      image = nixosConfigurations.infrared.config.system.build.images.qemu-efi;
    };
  });

  # 后续接上 macOS 后放开下方一行：
  # darwinConfigurations = lib.attrsets.mergeAttrsList (
  #   map (it: it.darwinConfigurations or { }) (builtins.attrValues darwinSystems)
  # );

  # ==========================================
  # 2. 提交前检查（nix flake check）
  # ==========================================

  checks = forAllSystems (system: {
    pre-commit-check = pre-commit-hooks.lib.${system}.run {
      src = mylib.relativeToRoot ".";
      hooks = {
        nixfmt = {
          enable = true;
          settings.width = 100;
        };
        typos = {
          enable = true;
          settings = {
            write = true;
            configPath = ".typos.toml";
            # 钩子直接传入文件路径，需在此重复排除输入法词库。
            exclude = "rime-data/|home/base/gui/rime/flypy_user.txt";
          };
        };
        prettier = {
          enable = true;
          settings = {
            write = true;
            configPath = ".prettierrc.yaml";
          };
        };
      };
    };
  });

  # ==========================================
  # 3. 仓库开发环境（nix develop）
  # ==========================================

  devShells = forAllSystems (
    system:
    let
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      default = pkgs.mkShell {
        packages = with pkgs; [
          # 提供交互式 Bash，确保 cc 使用 GCC 编译 Neovim 的 Tree-sitter 解析器。
          bashInteractive
          gcc

          # Nix 格式化、未使用变量检查与静态分析
          nixfmt
          deadnix
          statix

          # 拼写检查和文档格式化
          typos
          prettier
        ];
        name = "dots";
        # 进入开发环境时，安装上方检查配置生成的 Git 钩子。
        inherit (self.checks.${system}.pre-commit-check) shellHook;
      };
    }
  );

  # ==========================================
  # 4. 仓库代码自动格式化器（nix fmt）
  # ==========================================

  # 运行 `nix fmt` 时自动调用官方 nixfmt 统一整理全仓 .nix 文件缩进
  formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);
}
