# I.R.I.S NIX — 两台桌面的服务密钥
{
  agenix,
  config,
  lib,
  mysecrets,
  pkgs,
  ...
}:
let
  cfg = config.modules.secrets;
  desktop = "${mysecrets}/desktop";
  files = if builtins.pathExists desktop then builtins.readDir desktop else { };
in
{
  imports = [ agenix.nixosModules.default ];

  options.modules.secrets = {
    desktop.enable = lib.mkEnableOption "以本机 SSH 主机密钥解密桌面服务密文";
    preservation.enable = lib.mkEnableOption "在内存根目录主机上直接使用持久盘中的 SSH 主机密钥";
  };

  config = lib.mkIf cfg.desktop.enable {
    environment.systemPackages = [
      pkgs.ragenix
      pkgs.age
    ];
    age.identityPaths = [
      (
        if cfg.preservation.enable then
          "/persistent/etc/ssh/ssh_host_ed25519_key"
        else
          "/etc/ssh/ssh_host_ed25519_key"
      )
    ];

    # 仅接收 desktop/ 下的普通密文文件，订阅由仓库外的 age 流程管理。
    age.secrets = lib.mapAttrs' (
      name: type:
      assert type == "regular" && builtins.match "[a-z0-9][a-z0-9_-]*[.]age" name != null;
      lib.nameValuePair (lib.removeSuffix ".age" name) {
        file = "${desktop}/${name}";
        mode = "0400";
        owner = "root";
      }
    ) files;
  };
}
