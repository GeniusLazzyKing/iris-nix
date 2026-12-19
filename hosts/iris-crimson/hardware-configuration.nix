# =============================================================================
# I.R.I.S NIX — crimson 主机硬件扫描、磁盘挂载与 UEFI 引导配置
# =============================================================================
#
# 文件用途:
#   定义主力机 crimson 的早期内核驱动、物理分区 UUID 挂载点、Swap 交换分区、
#   CPU 微码补丁、蓝牙固件以及 systemd-boot UEFI 引导器与内核分支。
#
# 系统定位:
#   位于 hosts/iris-crimson/hardware-configuration.nix，由同级 default.nix 导入；
#   已纳入手动 Git 维护，切勿使用 nixos-generate-config 直接覆盖。
#
# =============================================================================

{
  config,
  lib,
  pkgs,
  modulesPath,
  ...
}:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  # ==========================================
  # 1. UEFI 引导加载器与内核分支
  # ==========================================

  # --- 启用 UEFI 引导加载器 ---
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.enable = true;

  # ==========================================
  # 2. 早期初始化内存盘（initrd）与内核模块
  # ==========================================

  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "ata_generic"
    "ehci_pci"
    "ahci"
    "usb_storage"
    "sd_mod"
    "sdhci_pci"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-intel" ];
  boot.extraModulePackages = [ ];

  # ==========================================
  # 3. 物理磁盘分区挂载与 Swap
  # ==========================================

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/7993b60c-68ef-41df-9123-d251a0009075";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/B81D-958A";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  fileSystems."/home" = {
    device = "/dev/disk/by-uuid/aa0414df-0d5f-4059-b11c-8b0c585b0efb";
    fsType = "ext4";
  };

  fileSystems."/data" = {
    device = "/dev/disk/by-uuid/a95b4199-34d4-47e1-801f-e79af2ded0c9";
    fsType = "ext4";
  };

  swapDevices = [
    { device = "/dev/disk/by-uuid/5e9f2683-f8b8-414f-8385-ec4112d15f4c"; }
  ];

  # ==========================================
  # 4. 平台架构与处理器微码
  # ==========================================

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

  # ==========================================
  # 5. 蓝牙固件（Broadcom BCM20702A1）
  # ==========================================

  # 单独放行本机蓝牙芯片所需的非自由固件包
  nixpkgs.config.allowUnfreePackages = [ "broadcom-bt-firmware" ];

  # 供 btusb 驱动在初始化时加载固件补丁（USB ID：0a5c:21e6）
  hardware.firmware = [ pkgs.broadcom-bt-firmware ];
}
