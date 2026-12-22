# I.R.I.S NIX — 安装后的文本系统，桌面由 Niri 提供 GCR SSH 代理。
{ myvars, ... }:
{
  # 保留安装后文本系统原有的网络管理入口，桌面系统使用 iwd。
  networking.networkmanager.enable = true;
  users.users."${myvars.username}".extraGroups = [ "networkmanager" ];
  programs.ssh.startAgent = true;
}
