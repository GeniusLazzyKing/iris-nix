# I.R.I.S NIX — iris-uv 安装系统和桌面共用的启动、账户与网络设置
{
  disko,
  myvars,
  pkgs,
  ...
}:
{
  imports = [
    disko.nixosModules.default
    ./disko-fs.nix
    ./hardware-configuration.nix
    ./preservation.nix
  ];

  networking = {
    hostName = "iris-uv";
    networkmanager.enable = true;
  };

  # 根目录在重启时重建，沿用安装时写入持久盘的密码散列。
  users.mutableUsers = false;
  users.users.${myvars.username} = {
    hashedPasswordFile = "/persistent/etc/iris-uv/password-hash";
    extraGroups = [ "networkmanager" ];
  };
  services.openssh.settings = {
    PasswordAuthentication = false;
    KbdInteractiveAuthentication = false;
  };

  environment.systemPackages = with pkgs; [
    gnumake
    just
    nix-output-monitor
  ];

  boot.tmp.cleanOnBoot = true;
  system.stateVersion = "26.11";
}
