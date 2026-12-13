# =============================================================================
# I.R.I.S NIX — crimson 主机节点配置入口
# =============================================================================
#
# 文件用途:
#   声明主力机 crimson 的系统层（nixos-modules）与用户层（home-modules）入口清单，
#   由上层 outputs/x86_64-linux/default.nix 通过 haumea 自动扫描并汇总。
#
# 系统定位:
#   单机组装清单（对应命令 --flake ~/iris-nix#crimson）；
#   采用 @args + 属性集合并（//）写法，将模块清单与依赖参数一次性传入 mylib.nixosSystem。
#
# =============================================================================

{
  # 注意：即使本文件正文未直接使用下列参数，也不可删除！
  # 因为 haumea 会按函数参数签名懒加载传入对应字段，
  # 这些参数会被打包进 args 并透传给内部的 mylib.nixosSystem 工厂函数。
  inputs,
  lib,
  myvars,
  mylib,
  system,
  genSpecialArgs,
  ...
}@args:

let
  # --- 主机构建名 ---
  # 决定命令行 --flake ~/iris-nix#<名字> 的后缀
  name = "crimson";

  # ==========================================
  # 1. 基础模块集合（系统层 + 用户层）
  # ==========================================
  base-modules = {
    # --- 系统级模块清单（NixOS） ---
    nixos-modules =
      (map mylib.relativeToRoot [
        "hosts/iris-${name}"
        "modules/base"
        "modules/nixos"
      ])
      ++ [
        {
          # 主力机开启桌面与防豆腐块字体套件（未来的无头小服务器不写这行即保持关闭）
          modules.desktop.fonts.enable = true;
        }
      ];

    # --- 用户级模块清单（Home Manager） ---
    # 指向 crimson 专属用户入口，由它再去汇总角色清单与本机覆盖项
    home-modules = map mylib.relativeToRoot [
      "home/hosts/iris-${name}.nix"
    ];
  };
in
{
  # ==========================================
  # 2. 导出 crimson 主机配置
  # ==========================================
  # 利用 // 运算符把 base-modules 与顶部捕获的 args 合并为一个完整属性集传入工厂
  nixosConfigurations = {
    "${name}" = mylib.nixosSystem (base-modules // args);
  };
}
