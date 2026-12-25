# I.R.I.S NIX — iris-uv 台式机
{
  lib,
  myvars,
  pkgs,
  ...
}:
{
  imports = [
    ./base.nix
    ./hardware-nvidia.nix
    ./hardware-bluetooth.nix
  ];

  # X870E HERO 将 USB-C 控制器的资源也列在 Windows 代理 MSFT8000 下。
  # 只回移上游 v3 1/2 的设备 ID，保留真实控制器。更换内核时复查，合入后删除。
  # https://lore.kernel.org/linux-acpi/20260829145516.13500-2-edward.blair@gmail.com/
  boot.kernelPatches = lib.optional (pkgs.linuxPackages_latest.kernel.version == "7.3.8") {
    name = "acpi-skip-msft8000-serial-bus";
    patch = builtins.toFile "acpi-skip-msft8000-serial-bus.patch" ''
      --- a/drivers/acpi/scan.c
      +++ b/drivers/acpi/scan.c
      @@ -1839 +1839,2 @@ static bool acpi_device_enumeration_by_parent(struct acpi_device *device)
      -		{"MSHW0028", },
      +		{"MSHW0028", },
      +		{"MSFT8000", },
    '';
  };

  # 保留 disko 创建的 32 GiB SSD 交换文件，换出前先用 zswap 压缩冷页。
  # 压缩池按需增长，最多用 10% 的物理内存，给模型和游戏留出页缓存。
  zramSwap.enable = false;
  boot.zswap = {
    enable = true;
    compressor = "zstd";
    maxPoolPercent = 10;
  };

  # 减少桌面匿名页换出，提前唤醒 kswapd，避免内存碎片触发额外回收。
  boot.kernel.sysctl = {
    "vm.swappiness" = 20;
    "vm.watermark_scale_factor" = 100;
    "vm.watermark_boost_factor" = 0;
  };

  # 保留有线 DHCP 和 iwd，随 Mihomo 启停接管和恢复 DNS。
  modules.networking.mihomo.resolvedIntegration = true;

  services.sunshine.enable = true;

  # 与参考仓库的推理主机一样，由普通用户构建镜像，注销后保留用户服务。
  virtualisation.podman.enable = true;
  users.users.${myvars.username} = {
    extraGroups = [ "render" ];
    linger = true;
  };
  environment.systemPackages = [ pkgs.llama-swap ];
}
