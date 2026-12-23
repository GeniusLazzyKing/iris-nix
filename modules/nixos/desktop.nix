# =============================================================================
# I.R.I.S NIX — NixOS 桌面角色入口
# =============================================================================
#
# 组合基础配置和桌面模块。主机输出选择合成器，Home Manager 提供会话入口。
#
# =============================================================================

{
  pkgs,
  config,
  lib,
  myvars,
  ...
}:
let
  cfgWayland = config.modules.desktop.wayland;

  # tuigreet 逐行居中。棱镜两面之间留一列，轮廓取自 Waybar 的 iris-prism.svg。
  login = (pkgs.formats.toml { }).generate "iris-tuigreet.toml" {
    display = {
      show_title = false;
      show_time = true;
      time_format = "%H:%M";
      greeting = ''
        █ █
        ██ ██
        ███ ███
        ████ ████
        █████ █████
        ██████ ██████
        ███████ ███████
        ████████ ████████
        ██████ ██████
        ███ ███

        I.R.I.S
        ${config.networking.hostName}
      '';
    };
    layout.width = 45;
    theme = {
      text = "gray";
      time = "gray";
      container = "black";
      border = "darkgray";
      greet = "gray";
      prompt = "gray";
      input = "gray";
      action = "darkgray";
      button = "gray";
    };
  };
in
{
  imports = [
    ./base
    ../base
    ./desktop
  ];

  options.modules.desktop.wayland.enable = lib.mkEnableOption "Wayland 桌面登录与会话管理";

  config = lib.mkIf cfgWayland.enable {
    # Linux 文字控制台共用 16 色，按 ANSI 顺序排列。底色和正文取自 Waybar。
    console.colors = [
      "1d2021"
      "cc241d"
      "98971a"
      "d79921"
      "458588"
      "b16286"
      "689d6a"
      "ebdbb2"
      "928374"
      "fb4934"
      "b8bb26"
      "fabd2f"
      "83a598"
      "d3869b"
      "8ec07c"
      "fbf1c7"
    ];

    services = {
      xserver.enable = false;
      greetd = {
        enable = true;
        settings.default_session = {
          # 以桌面用户运行登录界面，让 $HOME 指向 Home Manager 部署的会话脚本。
          user = myvars.username;
          command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd $HOME/.wayland-session --config ${login}";
        };
      };
    };
  };
}
