# I.R.I.S NIX — 桌面游戏运行环境
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.modules.desktop.gaming;
in
{
  options.modules.desktop.gaming.enable = lib.mkEnableOption "Steam 与独立 Windows 游戏的图形和手柄支持";

  config = lib.mkIf cfg.enable {
    # Steam 由 Home Manager 提供沙箱入口，避免同时安装一份宿主客户端。
    nixpkgs.config.allowUnfreePackages = [
      "steam"
      "steam-unwrapped"
    ];
    hardware.graphics.enable32Bit = true;
    hardware.steam-hardware.enable = true;
    environment.variables.UMU_PROTONPATH = "${pkgs.dwproton-bin.steamcompattool}";
    # Niri 在有 X11 请求时按需启动卫星进程。
    environment.systemPackages = lib.optional config.programs.niri.enable pkgs.xwayland-satellite;
  };
}
