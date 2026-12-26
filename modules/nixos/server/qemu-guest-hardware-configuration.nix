# I.R.I.S NIX — 与 nixpkgs 的 qemu-efi 磁盘镜像使用相同的卷标
{ ... }:
{
  imports = [ ./qemu-guest.nix ];
  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = false;
  };
  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/nixos";
      fsType = "ext4";
      autoResize = true;
    };
    "/boot" = {
      device = "/dev/disk/by-label/ESP";
      fsType = "vfat";
      options = [ "umask=0077" ];
    };
  };
}
