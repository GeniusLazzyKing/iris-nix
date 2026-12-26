# I.R.I.S NIX — 已签名 Nix 文件缓存的局域网只读入口
{ myvars, ... }:
{
  # 只在真实数据盘上初始化目录。Nginx 本身不需要写权限。
  systemd.services.infrared-cache-init = {
    requires = [ "data.mount" ];
    after = [ "data.mount" ];
    unitConfig.ConditionPathIsMountPoint = "/data";
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ProtectSystem = "strict";
      ReadWritePaths = [ "/data" ];
    };
    script = ''
      test ! -L /data/nix-cache
      if [ ! -e /data/nix-cache ]; then
        mkdir -m 0755 /data/nix-cache
        printf 'StoreDir: /nix/store\n' > /data/nix-cache/nix-cache-info
        chown ${myvars.username}:${myvars.username} /data/nix-cache
      fi
      test -f /data/nix-cache/nix-cache-info
    '';
  };

  systemd.services.nginx = {
    requires = [ "infrared-cache-init.service" ];
    bindsTo = [ "data.mount" ];
    after = [
      "data.mount"
      "infrared-cache-init.service"
    ];
    unitConfig.ConditionPathIsMountPoint = "/data";
  };

  networking.firewall.allowedTCPPorts = [ 8100 ];
  services.nginx = {
    enable = true;
    virtualHosts."iris-infrared" = {
      listen = [
        {
          addr = "0.0.0.0";
          port = 8100;
        }
      ];
      root = "/data/nix-cache";
      extraConfig = ''
        allow 127.0.0.1;
        allow 10.0.0.0/8;
        allow 172.16.0.0/12;
        allow 192.168.0.0/16;
        deny all;
        disable_symlinks on;
      '';
      locations."~ ^/(nix-cache-info|[a-z0-9]+[.]narinfo|nar/[a-z0-9]+[.]nar([.][a-z0-9]+)?)$" = {
        extraConfig = ''
          limit_except GET { deny all; }
        '';
      };
      locations."/".return = "404";
    };
  };
}
