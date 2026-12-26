# I.R.I.S NIX — NAS 上的常驻服务，系统盘可重建，数据盘独立迁移
{
  mylib,
  myvars,
  pkgs,
  ...
}:
{
  imports = [
    (mylib.relativeToRoot "modules/nixos/server/qemu-guest-hardware-configuration.nix")
    ./homelab-services/nix-cache.nix
  ];

  networking = {
    hostName = "iris-infrared";
    useDHCP = true;
  };
  system.stateVersion = "26.11";

  # 数据盘未接入时仍能登录修复。只由安装入口初始化空盘，开机绝不格式化。
  fileSystems."/data" = {
    device = "/dev/disk/by-label/iris-data";
    fsType = "ext4";
    options = [
      "nofail"
      "nodev"
      "nosuid"
      "noexec"
      "x-systemd.device-timeout=10s"
    ];
  };

  users.users.${myvars.username}.openssh.authorizedKeys.keys = myvars.mainSshAuthorizedKeys;

  # 首次启动在虚拟机的本地显示器设置口令，镜像里没有预设密码或私钥。
  systemd.services.infrared-enroll = {
    description = "Set the local administrator password on the VM console";
    wantedBy = [ "getty@tty1.service" ];
    before = [ "getty@tty1.service" ];
    after = [ "systemd-user-sessions.service" ];
    unitConfig.ConditionPathExists = "!/var/lib/infrared/enrolled";
    serviceConfig = {
      Type = "oneshot";
      StateDirectory = "infrared";
      StandardInput = "tty-force";
      StandardOutput = "tty";
      StandardError = "tty";
      TTYPath = "/dev/tty1";
      TimeoutStartSec = "infinity";
    };
    script = ''
      echo "I.R.I.S - Set the local password for ${myvars.username} on this console."
      ${pkgs.shadow}/bin/passwd ${myvars.username}
      touch /var/lib/infrared/enrolled
    '';
  };
}
