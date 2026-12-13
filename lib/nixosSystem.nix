# =============================================================================
# I.R.I.S NIX — NixOS 主机系统组装工厂
# =============================================================================
#
# 文件用途:
#   完全对齐 ryan4yin/nix-config 原版结构，封装 nixpkgs.lib.nixosSystem，
#   自动生成 specialArgs，并根据 home-modules 是否非空动态挂载 Home Manager。
#
# 系统定位:
#   由 lib/default.nix 导出为 mylib.nixosSystem，供 outputs/<架构>/src/*.nix 调用；
#   桌面主机传入非空 home-modules 自动启用用户配置，无头服务器留空即可自动跳过。
#
# =============================================================================

{
  inputs,
  lib,
  system,
  genSpecialArgs,
  nixos-modules,
  home-modules ? [ ],
  specialArgs ? (genSpecialArgs system),
  myvars,
  ...
}:

let
  # 从 flake 输入中解构出核心仓库与 Home Manager 模块
  inherit (inputs) nixpkgs home-manager;
in
nixpkgs.lib.nixosSystem {
  inherit system specialArgs;

  # 组装最终模块列表：系统级模块 +（若 home-modules 非空则自动追加 Home Manager 配置）
  modules =
    nixos-modules
    ++ (lib.optionals ((lib.lists.length home-modules) > 0) [
      # 1. 引入 Home Manager 的 NixOS 联动模块
      home-manager.nixosModules.home-manager
      {
        # 共用系统级 pkgs 仓库，避免重复实例化两套 nixpkgs
        home-manager.useGlobalPkgs = true;

        # 将用户级软件安装到 /etc/profiles/per-user/<用户名>
        home-manager.useUserPackages = true;

        # 若 ~/.config 下已存在同名旧配置文件，自动改名加后缀备份，防止覆盖报错
        home-manager.backupFileExtension = "home-manager.backup";

        # 把 specialArgs 继续向下传递给所有 home 模块
        home-manager.extraSpecialArgs = specialArgs;

        # 将主机传入的 home-modules 全部绑定到全局参数表定义的主用户名
        home-manager.users."${myvars.username}".imports = home-modules;
      }
    ]);
}
