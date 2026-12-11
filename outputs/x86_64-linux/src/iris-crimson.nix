# =============================================================================
# I.R.I.S NIX — crimson 主机节点配置入口
# =============================================================================
#
# 文件用途:
#   声明主力机 crimson 的 NixOS 系统构建入口，
#   由上层 outputs/x86_64-linux/default.nix 通过 haumea 自动扫描并汇总。
#
# 系统定位:
#   单机组装清单（对应命令 --flake ~/iris-nix#crimson）；
#   后续新增服务器或虚拟机时，可直接复制本文件并修改顶部 name。
#
# =============================================================================

{
  lib,
  mylib,
  system,
  genSpecialArgs,
  ...
}:

let
  # --- 主机构建名 ---
  # 决定命令行 --flake ~/iris-nix#<名字> 的后缀
  name = "crimson";

  # --- 主机模块清单 ---
  # 通过 mylib.relativeToRoot 从仓库根目录起算路径，免去手数 ../../../
  modules = map mylib.relativeToRoot [
    "configuration.nix"
    "modules"
  ];
in
{
  # ==========================================
  # 1. 主机系统配置（nixosConfigurations）
  # ==========================================

  # 用 "${name}" 自动填成 crimson；inherit 同名照搬 system 与 modules
  nixosConfigurations."${name}" = lib.nixosSystem {
    inherit system modules;

    # 传入打包好的额外参数（含 inputs、mylib、myvars）
    specialArgs = genSpecialArgs system;
  };
}
