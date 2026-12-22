# I.R.I.S NIX — RTX 5090 与 Niri
{ config, pkgs, ... }:
{
  # 显示器直连独显，保留 AMD 核显的内核驱动，无需 PRIME 卸载。
  services.xserver.videoDrivers = [ "nvidia" ];
  nixpkgs.config.allowUnfreePackages = [
    "nvidia-x11"
    "nvidia-settings"
  ];
  hardware.graphics.enable = true;
  hardware.nvidia = {
    open = true;
    package = config.boot.kernelPackages.nvidiaPackages.production;
    modesetting.enable = true;
    powerManagement.enable = true;
    nvidiaSettings = true;
  };

  services.sunshine.settings = {
    max_bitrate = 20000; # Kbps
    nvenc_preset = 3;
    nvenc_twopass = "full_res";
  };

  # Niri 启动后，等待至少一个显示输出就绪再开始捕获。
  systemd.user.services.sunshine = {
    after = [ "niri.service" ];
    # 当前 Sunshine 找不到 libcuda.so.1，仅为本服务补上驱动路径。
    # 包自身能找到驱动并通过 NVENC 探测后可移除。
    environment.LD_LIBRARY_PATH = "${pkgs.addDriverRunpath.driverLink}/lib";
    preStart = ''
      for _ in {1..20}; do
        if ${config.programs.niri.package}/bin/niri msg outputs | ${pkgs.gnugrep}/bin/grep -q '^Output '; then
          exit 0
        fi
        sleep 0.5
      done

      echo "Sunshine requires at least one Niri output" >&2
      exit 1
    '';
  };
}
