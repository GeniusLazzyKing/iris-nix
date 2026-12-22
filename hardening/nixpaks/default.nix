# I.R.I.S NIX — 共享游戏沙箱
# 沿用 ryan4yin/nix-config 的 hardening/nixpaks，许可见 docs/ryan4yin-LICENSE.txt。
{
  config,
  pkgs,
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
  config = lib.mkIf config.modules.desktop.gaming.enable {
    # 只映射手柄节点，带键盘功能的复合设备不向游戏开放。
    systemd.tmpfiles.rules = [ "d /dev/gamepad-input 0755 root root -" ];
    services.udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="input", KERNEL=="event*|js*", ENV{ID_INPUT_JOYSTICK}=="1", ENV{ID_INPUT_KEYBOARD}!="1", RUN+="${pkgs.coreutils}/bin/ln -f $devnode /dev/gamepad-input/%k"
      ACTION=="remove", SUBSYSTEM=="input", KERNEL=="event*|js*", RUN+="${pkgs.coreutils}/bin/rm -f /dev/gamepad-input/%k"
    '';
    nixpkgs.overlays = [
      (_: super: {
        nixpaks = {
          umu = wrapper super ./umu.nix;
          steam = wrapper super ./steam.nix;
        };
      })
    ];
  };
}
