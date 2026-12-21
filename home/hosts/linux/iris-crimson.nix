# =============================================================================
# I.R.I.S NIX — crimson 主机专属用户配置入口
# =============================================================================
#
# 由 outputs/x86_64-linux/src/iris-crimson.nix 的 home-modules 引入。
# 本机使用 Linux 图形桌面角色，主机专属的用户设置也在此处声明。
#
# =============================================================================

{ config, ... }:
let
  mkSymlink = config.lib.file.mkOutOfStoreSymlink;
in
{
  imports = [
    ../../linux/gui.nix
  ];

  modules.desktop.niri.enable = true;

  # 将当前主机的显示输出配置与公共 KDL 一起部署到 ~/.config/niri/。
  xdg.configFile."niri/niri-hardware.kdl".source =
    mkSymlink "${config.home.homeDirectory}/iris-nix/hosts/iris-crimson/niri-hardware.kdl";
}
