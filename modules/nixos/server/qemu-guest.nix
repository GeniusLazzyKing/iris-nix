# I.R.I.S NIX — QEMU 客户机，保留虚拟显示器和串口两套控制台
{ modulesPath, ... }:
{
  imports = [ (modulesPath + "/profiles/qemu-guest.nix") ];

  boot.kernelParams = [
    "console=tty0"
    "console=ttyS0,115200"
  ];
  boot.growPartition = true;
  services.qemuGuest.enable = true;
  services.cloud-init.enable = false;
}
