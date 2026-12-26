# =============================================================================
# I.R.I.S NIX — Dunst 桌面通知
# =============================================================================

{ lib, pkgs, ... }:
let
  # 沿用 Dotfiles 的深色背景和正文，边框使用桌面的 Gruvbox 绿和黄。
  colors = {
    background = "#282828";
    foreground = "#ebdbb2";
    frame_color = "#b8bb26";
    highlight = "#83a598";
  };
in
{
  services.dunst = {
    enable = true;
    settings = {
      global = {
        follow = "keyboard";
        width = 270;
        height = "(0, 600)";
        origin = "top-right";
        offset = "(18, 18)";
        notification_limit = 30;
        separator_height = 2;
        padding = 4;
        horizontal_padding = 6;
        frame_width = 2;
        gap_size = 2;
        separator_color = "frame";
        sort = "update";
        font = "Maple Mono NF CN 14";
        format = "<b>%s</b>\\n%b";
        alignment = "center";
        vertical_alignment = "top";
        show_age_threshold = -1;
        history_length = 30;

        # 用现有的启动器和默认浏览器代替 Arch 上的绝对路径。
        dmenu = "${lib.getExe pkgs.fuzzel} --dmenu";
        browser = lib.getExe' pkgs.xdg-utils "xdg-open";
        mouse_left_click = "close_current";
        mouse_middle_click = "do_action, close_current";
        mouse_right_click = "context_all";
      };

      urgency_low = colors // {
        timeout = 7;
      };
      urgency_normal = colors // {
        timeout = 12;
        override_pause_level = 15;
      };
      urgency_critical = colors // {
        frame_color = "#fabd2f";
        foreground = "#fbf1c7";
        timeout = 0;
        override_pause_level = 60;
      };
    };
  };
}
