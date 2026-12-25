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

  # 沿用 Waybar 棱镜的轮廓，两面都用壁纸的米色 #ebdbb2。tuigreet 逐行居中。
  esc = builtins.fromJSON ''"\u001b"'';
  cream = "${esc}[37m";
  stone = "${esc}[90m";
  prism =
    lib.concatMapStringsSep "\n"
      (
        width:
        let
          face = lib.concatStrings (lib.replicate width "█");
        in
        "${cream}${face} ${face}"
      )
      [
        1
        2
        3
        4
        5
        6
        7
        8
        6
        3
      ];
  login = (pkgs.formats.toml { }).generate "iris-tuigreet.toml" {
    display = {
      show_title = false;
      show_time = true;
      time_format = "%H:%M";
      greeting = "${prism}\n\n${cream}I.R.I.S\n${stone}${config.networking.hostName}";
    };
    layout.width = 35;
    theme = {
      text = "gray";
      time = "gray";
      border = "black";
      container = "black";
      greet = "gray";
      prompt = "gray";
      input = "gray";
      action = "darkgray";
      button = "gray";
    };
  };

  # 在 greetd 的登录会话内等启动结束，避免让 systemd 等待自身的启动任务。
  # 网络迟迟未就绪、系统降级或查询失败时仍允许本地登录。
  greeter = pkgs.writeShellScript "iris-tuigreet" ''
    ${pkgs.coreutils}/bin/timeout --foreground --kill-after=1s 10s \
      ${config.systemd.package}/bin/systemctl is-system-running --wait --quiet || true

    # 只清除当前登录终端上的启动文字，保留日志和 Gruvbox 色板。
    printf '\033[2J\033[H'
    exec ${pkgs.tuigreet}/bin/tuigreet --time --cmd "$HOME/.wayland-session" --config ${login}
  '';
in
{
  imports = [
    ./base
    ../base
    ./desktop
  ];

  options.modules.desktop = {
    wayland = {
      enable = lib.mkEnableOption "Wayland 桌面登录与会话管理";
    };
  };

  config = lib.mkIf cfgWayland.enable {
    # Linux 各文字控制台共用 Gruvbox 色板。0、7、8 对应 Waybar 的底色、正文、灰边。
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
        settings = {
          default_session = {
            # 会话脚本由 Home Manager 部署到桌面用户的家目录。
            user = myvars.username;
            command = toString greeter;
          };
        };
      };
    };
  };
}
