# I.R.I.S NIX — 桌面应用与游戏沙箱
# 沿用 ryan4yin/nix-config 的 hardening/nixpaks，许可见 docs/ryan4yin-LICENSE.txt。
{
  config,
  pkgs,
  pkgs-master,
  lib,
  nixpak,
  ...
}:
let
  callArgs = {
    mkNixPak = nixpak.lib.nixpak {
      inherit (pkgs) lib;
      inherit pkgs;
    };
  };
  wrapper = _pkgs: path: (_pkgs.callPackage path callArgs);
in
{
  config = {
    # 聊天客户端使用本仓库锁定的 master 包，沙箱运行环境仍由系统提供。
    nixpkgs.overlays = [
      (_: super: {
        nixpaks = {
          qq = wrapper pkgs-master ./qq.nix;
          wechat = wrapper pkgs-master ./wechat.nix;
          umu = wrapper super ./umu.nix;
          steam = wrapper super ./steam.nix;
        };
      })
    ];

    # 只映射手柄节点，带键盘功能的复合设备不向游戏开放。
    systemd.tmpfiles.rules = lib.mkIf config.modules.desktop.gaming.enable [
      "d /dev/gamepad-input 0755 root root -"
    ];
    services.udev.extraRules = lib.mkIf config.modules.desktop.gaming.enable ''
      ACTION=="add", SUBSYSTEM=="input", KERNEL=="event*|js*", ENV{ID_INPUT_JOYSTICK}=="1", ENV{ID_INPUT_KEYBOARD}!="1", RUN+="${pkgs.coreutils}/bin/ln -f $devnode /dev/gamepad-input/%k"
      ACTION=="remove", SUBSYSTEM=="input", KERNEL=="event*|js*", RUN+="${pkgs.coreutils}/bin/rm -f /dev/gamepad-input/%k"
    '';
  };
}
