# =============================================================================
# I.R.I.S NIX — Kitty 终端模拟器配置（Maple Mono NF CN + 无边框 + Gruvbox Dark）
# =============================================================================
#
# 文件用途:
#   配置 GPU 加速终端 Kitty，加载系统已安装的 Maple Mono NF CN 等宽连字图标字体，
#   关闭客户端顶部标题栏以适配 Wayland 平铺桌面，并内嵌标准 Gruvbox Dark 配色。
#
# 系统定位:
#   属于跨平台图形终端模块（home/base/gui/terminal/kitty.nix），
#   由同级 default.nix 自动加载，自动生成 ~/.config/kitty/kitty.conf。
#
# =============================================================================

{ config, lib, ... }:

{
  # 只给 Kitty 指定 Fish，系统登录和 SSH 继续使用 Bash。
  programs.fish = {
    enable = true;
    shellAliases = {
      inherit (config.programs.bash.shellAliases)
        l
        ll
        lla
        tree
        ;
    };
  };

  programs.kitty = {
    enable = true;

    # ==========================================
    # 1. 字体配置（自动匹配 Regular / Bold / Italic 变体）
    # ==========================================
    font = {
      name = "Maple Mono NF CN";
      size = 13;
    };

    # ==========================================
    # 2. 窗口外观与交互行为
    # ==========================================
    settings = {
      shell = lib.getExe config.programs.fish.package;

      # --- 去掉顶部窗口栏（隐藏客户端标题栏与系统边框） ---
      hide_window_decorations = "yes";

      # --- 画面边距与光标 ---
      window_padding_width = 0;
      cursor_shape = "beam";
      confirm_os_window_close = 0;
      enable_audio_bell = false;

      # --- Gruvbox Dark（Medium #282828）标准色板 ---
      # 与 btop（gruvbox_dark_v2）及 Starship 保持同源暗灰底色
      background = "#282828";
      foreground = "#ebdbb2";
      cursor = "#ebdbb2";
      cursor_text_color = "#282828";
      selection_background = "#ebdbb2";
      selection_foreground = "#282828";
      url_color = "#83a598";

      # 16 色终端映射（Normal 0-7 / Bright 8-15）
      color0 = "#282828";
      color8 = "#928374";
      color1 = "#cc241d";
      color9 = "#fb4934";
      color2 = "#98971a";
      color10 = "#b8bb26";
      color3 = "#d79921";
      color11 = "#fabd2f";
      color4 = "#458588";
      color12 = "#83a598";
      color5 = "#b16286";
      color13 = "#d3869b";
      color6 = "#689d6a";
      color14 = "#8ec07c";
      color7 = "#a89984";
      color15 = "#ebdbb2";
    };
  };
}
