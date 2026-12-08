{ pkgs, ... }:
{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # 实际刷机/构建前替换为 T430 真实的 hardware-configuration.nix 挂载
  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };

  networking.hostName = "crimson";
  networking.networkmanager.enable = true;

  time.timeZone = "Asia/Shanghai";

  environment.systemPackages = with pkgs; [
    vim
    git
    tmux
  ];

  system.stateVersion = "26.11";
}
