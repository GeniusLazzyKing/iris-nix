# I.R.I.S NIX — 由各桌面主机选择是否安装聊天客户端
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.modules.desktop.messaging.enable = lib.mkEnableOption "安装 Nixpak 封装的 QQ 和微信";

  config = lib.mkIf config.modules.desktop.messaging.enable {
    home.packages = with pkgs; [
      nixpaks.qq
      nixpaks.wechat
    ];
  };
}
