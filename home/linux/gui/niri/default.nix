# =============================================================================
# I.R.I.S NIX — Niri 用户配置
# =============================================================================
#
# 由 home/linux/gui/default.nix 自动导入，在对应的主机用户配置中启用。
# 公共 KDL 链接到工作区，保存后由 Niri 重新加载。
# niri-hardware.kdl 由 home/hosts/linux/ 下的主机入口单独提供。
#
# =============================================================================

{
  pkgs,
  config,
  lib,
  ...
}:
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

        # greetd 只调用统一的用户会话入口，合成器的启动方式由 Home Manager 决定。
        home.file.".wayland-session" = {
          source = pkgs.writeScript "init-session" ''
            #!${pkgs.runtimeShell}
            # niri-session 拒绝复用仍在运行的会话，重新登录时先停止旧实例。
            systemctl --user is-active --quiet niri.service && systemctl --user stop niri.service
            exec /run/current-system/sw/bin/niri-session
          '';
          executable = true;
        };
      }
    ]
  );
}
