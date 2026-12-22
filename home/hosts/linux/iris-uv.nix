# I.R.I.S NIX — iris-uv 用户桌面
{ config, ... }:
let
  mkSymlink = config.lib.file.mkOutOfStoreSymlink;
in
{
  imports = [ ../../linux/gui.nix ];

  modules.desktop.gaming.enable = true;
  modules.desktop.niri.enable = true;
  xdg.configFile."niri/niri-hardware.kdl".source =
    mkSymlink "${config.home.homeDirectory}/iris-nix/hosts/iris-uv/niri-hardware.kdl";
}
