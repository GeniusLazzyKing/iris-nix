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
  # 先用 map 批量拼接通用目录路径，再用 ++ 追加 crimson 独有的功能开关
  modules =
    (map mylib.relativeToRoot [
      "hosts/iris-${name}"
      "modules/base"
      "modules/nixos"
    ])
    ++ [
      {
        # 主力机开启桌面与防豆腐块字体套件（未来的无头小服务器和虚拟机不写这行即保持关闭）
        modules.desktop.fonts.enable = true;
      }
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
