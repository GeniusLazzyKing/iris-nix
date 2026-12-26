# =============================================================================
# I.R.I.S NIX — Linux 桌面工具
# =============================================================================
#
# 两台共用 Qt 控件主题，Portal 和窗口装饰由主机单独配置。快捷键和自启动仍由 Niri 管理。
#
# =============================================================================

{
  config,
  lib,
  pkgs,
  ...
}:
let
  theme = "Gruvbox-Dark-Brown";
in
{
  options.modules.desktop.qt.enable = lib.mkEnableOption "让 Qt 跟随桌面深浅色偏好并关闭 Qt 的 Wayland 窗口装饰";

  config = {
    # Home Manager 按样式名同时提供 Qt 5 和 Qt 6 的 Kvantum 插件。
    qt = {
      enable = true;
      style.name = "kvantum";
      kvantum = {
        enable = true;
        themes = [ (pkgs.gruvbox-kvantum.override { variant = theme; }) ];
        settings.General = { inherit theme; };
      };
    };

    home.sessionVariables = lib.mkIf config.modules.desktop.qt.enable {
      # 保留 XDG Desktop Portal 的系统偏好入口。
      QT_QPA_PLATFORMTHEME = "xdgdesktopportal";
      QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
    };

    home.packages = with pkgs; [
      fuzzel
      awww
    ];
  };
}
