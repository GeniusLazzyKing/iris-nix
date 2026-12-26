# I.R.I.S NIX — 绿联 NAS 上的无头 NixOS 虚拟机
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
  name = "infrared";
  modules = {
    nixos-modules = map mylib.relativeToRoot [
      "modules/nixos/server/server.nix"
      "hosts/iris-${name}"
    ];
  };
in
{
  nixosConfigurations.${name} = mylib.nixosSystem (modules // args);
}
