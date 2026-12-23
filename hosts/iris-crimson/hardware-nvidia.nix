# =============================================================================
# I.R.I.S NIX — iris-crimson 主机节点 NVIDIA 外接显示与 TTY 切换
# =============================================================================
#
# 文件用途:
#   为 ThinkPad T430 的文字控制台配置显示输出，接入 DisplayPort 显示器时
#   优先使用独显外接屏，拔线后自动切回 Intel 核显驱动的内屏。
#
# 系统定位:
#   位于 hosts/iris-crimson/，由同级 default.nix 显式引入；
#   沿用 Nouveau 驱动，仅调整 TTY1 至 TTY6 的映射，桌面输出仍由 Niri 管理。
#
# =============================================================================

{ pkgs, ... }:

let
  # --- 备料区：记录尚未处理的显示设备变动 ---
  pending = "/run/tty-display-pending";
in
{
  # ==========================================
  # 1. 显示器热插拔与显卡就绪通知
  # ==========================================

  # udev 只负责留下标记，交由 systemd 合并处理连续的插拔事件
  services.udev.extraRules = ''
    SUBSYSTEM=="drm", ACTION=="change", ENV{HOTPLUG}=="1", RUN+="${pkgs.coreutils}/bin/touch ${pending}"
    SUBSYSTEM=="graphics", ACTION=="add", KERNEL=="fb[0-9]*", RUN+="${pkgs.coreutils}/bin/touch ${pending}"
  '';

  systemd.paths.tty-display = {
    wantedBy = [ "multi-user.target" ];
    pathConfig.PathExists = pending;
  };

  # ==========================================
  # 2. 文字控制台输出（外接屏优先）
  # ==========================================

  systemd.services.tty-display = {
    description = "Route TTYs to the ThinkPad panel or external DisplayPort monitor";
    wantedBy = [ "multi-user.target" ];
    # 登录界面接管 TTY1 前，先把控制台映射到当前可用的显示器。
    before = [
      "getty@tty1.service"
      "greetd.service"
    ];
    serviceConfig.Type = "oneshot";
    path = [ pkgs.fbset ];

    script = ''
      # 先清除标记，运行期间若再次插拔，服务结束后会重新检查
      rm -f ${pending}
      sleep 0.3

      # 显卡初始化顺序可能变化，按驱动查找帧缓冲设备
      shopt -s nullglob
      internal=
      external=
      for fb in /sys/class/graphics/fb[0-9]*; do
        case "$(<"$fb/name")" in
          i915drmfb) internal="$fb" ;;
          nouveaudrmfb)
            for port in "$fb"/device/drm/card*/card*-DP-*/status; do
              if [[ "$(<"$port")" == connected ]]; then
                external="$fb"
                break
              fi
            done
            ;;
        esac
      done

      # 显卡尚未就绪时保留原映射，等帧缓冲设备注册后再处理
      target="''${external:-$internal}"
      [[ -n "$target" ]] || exit 0
      for tty in {1..6}; do
        con2fbmap "$tty" "''${target##*/fb}"
      done
    '';
  };
}
