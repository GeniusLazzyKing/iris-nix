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

  services.sunshine.enable = true;
  # 让用户服务也能访问 GPU 渲染设备。
  users.users.${myvars.username}.extraGroups = [ "render" ];
}
