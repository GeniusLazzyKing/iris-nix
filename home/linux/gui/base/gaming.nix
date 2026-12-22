# I.R.I.S NIX — Steam 和独立游戏启动器共用持久化的 ~/Gaming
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
  options.modules.desktop.gaming.enable = lib.mkEnableOption "安装 Nixpak 封装的 Steam 和 umu";

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      mangohud
      nixpaks.umu
      nixpaks.steam
    ];
  };
}
