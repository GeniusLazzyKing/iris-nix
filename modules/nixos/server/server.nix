# I.R.I.S NIX — 无头服务器的公共环境
{ ... }:
{
  # 不引入桌面的 Tailscale 信任接口，也不依赖 Home Manager。
  imports = [
    ../base/core.nix
    ../base/i18n.nix
    ../base/user-group.nix
    ../base/ssh.nix
    ../../base
  ];

  networking.firewall.enable = true;
  services.openssh.settings = {
    PermitRootLogin = "no";
    PasswordAuthentication = false;
    KbdInteractiveAuthentication = false;
  };
}
