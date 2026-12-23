# =============================================================================
# I.R.I.S NIX — iris-crimson 主机节点配置入口
# =============================================================================
#
# 文件用途:
#   声明主力机 iris-crimson 的系统层（nixos-modules）与用户层（home-modules）入口清单，
#   由上层 outputs/x86_64-linux/default.nix 通过 haumea 自动扫描并汇总。
#
# 系统定位:
#   单机组装清单（对应命令 --flake ~/iris-nix#crimson-niri）；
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
  # 与 uv 一样用短名组装路径和 Flake 输出，系统主机名在 hosts/iris-crimson 中设置。
  name = "crimson";

  # ==========================================
  # 1. 基础模块集合（系统层 + 用户层）
  # ==========================================
  base-modules = {
    # --- 系统级模块清单（NixOS） ---
    nixos-modules =
      (map mylib.relativeToRoot [
        "secrets/nixos.nix"
        "modules/nixos/desktop.nix"
        "hosts/iris-${name}"
      ])
      ++ [
        {
          # 主力机开启桌面与防豆腐块字体套件（未来的无头小服务器不写这行即保持关闭）
          modules.desktop.fonts.enable = true;
          modules.desktop.wayland.enable = true;
          modules.secrets.desktop.enable = true;
          # 原生 TUN 和本地面板，私有订阅保留在用户目录。
          modules.networking.mihomo.enable = true;
        }
      ];

    # --- 用户级模块清单（Home Manager） ---
    # 指向 iris-crimson 专属用户入口，由它再去汇总角色清单与本机覆盖项
    home-modules = map mylib.relativeToRoot [
      "home/hosts/linux/iris-${name}.nix"
    ];
  };

  # ==========================================
  # 2. 组合 Niri 桌面与主机基础配置
  # ==========================================
  modules-niri = {
    nixos-modules = [
      { programs.niri.enable = true; }
    ]
    ++ base-modules.nixos-modules;
    home-modules = base-modules.home-modules;
  };
in
{
  nixosConfigurations = {
    "${name}-niri" = mylib.nixosSystem (modules-niri // args);
  };
}
