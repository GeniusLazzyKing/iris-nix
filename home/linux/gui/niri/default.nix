# =============================================================================
# I.R.I.S NIX — Niri 用户配置
# =============================================================================
#
# 由 home/linux/gui/default.nix 自动导入，在对应的主机用户配置中启用。
# 公共 KDL 链接到工作区，保存后由 Niri 重新加载。
# niri-hardware.kdl 由 home/hosts/linux/ 下的主机入口单独提供。
#
# =============================================================================

{ config, lib, ... }:
let
  cfg = config.modules.desktop.niri;
in
{
  options.modules.desktop.niri = {
    enable = lib.mkEnableOption "niri compositor";
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        xdg.configFile =
          let
            mkSymlink = config.lib.file.mkOutOfStoreSymlink;
            confPath = "${config.home.homeDirectory}/iris-nix/home/linux/gui/niri/conf";
          in
          {
            "niri/config.kdl".source = mkSymlink "${confPath}/config.kdl";
            "niri/keybindings.kdl".source = mkSymlink "${confPath}/keybindings.kdl";
            "niri/spawn-at-startup.kdl".source = mkSymlink "${confPath}/spawn-at-startup.kdl";
            "niri/windowrules.kdl".source = mkSymlink "${confPath}/windowrules.kdl";
          };
      }
    ]
  );
}
