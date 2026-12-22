# I.R.I.S NIX — Niri 的 Waybar 配置
# 使用 sejjy/mechabar 的模块结构。Niri 已负责自启，避免重复启动状态栏。
{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf config.modules.desktop.niri.enable {
    home.packages = [ pkgs.waybar ];
    xdg.configFile."waybar".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/iris-nix/home/linux/gui/waybar/conf";

    # 默认图标主题缺少 Fcitx 英文状态图标，保留输入法切换时的图标变化。
    xdg.dataFile."icons/hicolor/scalable/devices/input-keyboard-symbolic.svg".source =
      ./input-keyboard-symbolic.svg;
  };
}
