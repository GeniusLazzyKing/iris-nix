# =============================================================================
# I.R.I.S NIX — 桌面无特权 Podman
# =============================================================================
#
# 主机自行启用 Podman。沿用参考仓库的桌面策略，容器由用户管理。
#
# =============================================================================

{ config, lib, ... }:
{
  config = lib.mkIf config.virtualisation.podman.enable {
    virtualisation = {
      podman = {
        dockerCompat = true;
        defaultNetwork.settings.dns_enabled = true;
      };

      # 用户会话无法写入 journal 时，限制单个容器的文件日志大小。
      containers.containersConf.settings.containers.log_size_max = 10 * 1024 * 1024;
    };

    # 不开放具有 root 权限的系统套接字，用户套接字不受影响。
    systemd.sockets.podman.enable = false;

    # autoPrune 针对系统存储。这里仅清理用户未使用的资源，保留带标签的镜像。
    systemd.user.services.podman-prune = {
      description = "Prune rootless podman resources";
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${lib.getExe config.virtualisation.podman.package} system prune -f";
      };
    };
    systemd.user.timers.podman-prune = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "weekly";
        Persistent = true;
      };
    };
  };
}
