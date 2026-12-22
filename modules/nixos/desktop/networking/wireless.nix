# I.R.I.S NIX — 桌面无线网络
# iwd 管理无线连接。地址分配继续使用 NixOS 的 DHCP 客户端。
{ pkgs, ... }:
{
  networking.wireless.iwd.enable = true;
  environment.systemPackages = [ pkgs.impala ];
}
