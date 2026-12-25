# I.R.I.S NIX — iris-uv 的 Niri 桌面输出
{
  inputs,
  lib,
  myvars,
  mylib,
  system,
  genSpecialArgs,
  ...
}@args:
let
  name = "uv";
  base-modules = {
    nixos-modules =
      (map mylib.relativeToRoot [
        "secrets/nixos.nix"
        "modules/nixos/desktop.nix"
        "hosts/iris-${name}"
        "hardening/nixpaks"
      ])
      ++ [
        {
          modules.desktop.fonts.enable = true;
          modules.desktop.wayland.enable = true;
          modules.secrets.desktop.enable = true;
          modules.secrets.preservation.enable = true;
          modules.desktop.gaming.enable = true;
          modules.networking.mihomo.enable = true;
        }
      ];
    home-modules = map mylib.relativeToRoot [
      "home/hosts/linux/iris-${name}.nix"
    ];
  };
  modules-niri = {
    nixos-modules = [ { programs.niri.enable = true; } ] ++ base-modules.nixos-modules;
    inherit (base-modules) home-modules;
  };
in
{
  nixosConfigurations."${name}-niri" = mylib.nixosSystem (modules-niri // args);
}
