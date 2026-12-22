# =============================================================================
# I.R.I.S NIX — 桌面音频与蓝牙
# =============================================================================
#
# 由桌面角色自动导入。无线网络和电源策略由各主机决定。
#
# =============================================================================

{ pkgs, ... }:
{
  # 由 PipeWire 提供 ALSA 和 PulseAudio 兼容接口。
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  security.rtkit.enable = true;
  services.pulseaudio.enable = false;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # 在终端和 TTY 中管理蓝牙设备。
  environment.systemPackages = [ pkgs.bluetui ];
}
