# =============================================================================
# I.R.I.S NIX — x86_64-linux 架构主机清单
# =============================================================================
#
# 文件用途:
#   集中声明所有 x86_64-linux 架构的主机系统配置入口，
#   交由上层 outputs/default.nix 统一收集与汇总。
#
# 系统定位:
#   iris-nix 仓库的架构级配置路由，由 outputs/default.nix 按芯片类型导入。
#
# =============================================================================

{
  lib,
  system,
  genSpecialArgs,
  ...
}:

{
  # ==========================================
  # 1. 主机系统配置（nixosConfigurations）
  # ==========================================

  # --- crimson 主机节点 ---
  # 单节点 NixOS 系统构建入口（对应 --flake ~/iris-nix#crimson）
  nixosConfigurations.crimson = lib.nixosSystem {
    # 直接照搬上层包裹里传进来的 system（即 "x86_64-linux"）
    inherit system;

    # 传入打包好的额外参数（含 inputs、mylib、myvars）
    specialArgs = genSpecialArgs system;

    modules = [
      # 主机核心系统配置模块（当前文件在两层子目录里，需要连退两级回到根目录）
      ../../configuration.nix
    ];
  };
}
