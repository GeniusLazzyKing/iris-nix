# =============================================================================
# I.R.I.S NIX — crimson 主机节点硬件与单机配置
# =============================================================================
#
# 文件用途:
#   定义主力机 crimson 的专属硬件扫描引入、UEFI 引导加载、网络与代理、
#   外设/桌面环境、用户账户以及系统状态基线。
#
# 系统定位:
#   位于 hosts/iris-crimson/，由 outputs/x86_64-linux/src/iris-crimson.nix
#   按文件夹路径直接加载；后续新增服务器或虚拟机时，在 hosts/ 下新建同名目录即可。
#
# =============================================================================

{
  config,
  myvars,
  lib,
  pkgs,
  ...
}:

let
  # --- 备料区：定义本机主机名 ---
  hostName = "crimson";
in
{
  # ==========================================
  # 1. 硬件扫描与系统引导
  # ==========================================

  imports = [
    # 引入同级目录下的硬件扫描文件（磁盘挂载与内核驱动）
    ./hardware-configuration.nix
  ];

  # --- UEFI 引导加载器 ---
  # 启用 systemd-boot 轻量级 UEFI 引导器
  boot.loader.systemd-boot.enable = true;
  # 允许切换配置时写入主板 EFI 启动项变量
  boot.loader.efi.canTouchEfiVariables = true;

  # ==========================================
  # 2. 网络连接、代理与本地化
  # ==========================================

  networking = {
    # 同名照搬上方备料区定义的主机名 "crimson"
    inherit hostName;

    # 启用纯 iwd 无线守护进程（配合 impala 管理网络连接）
    wireless.iwd.enable = true;

    # 系统级默认 HTTP/HTTPS 代理与直连白名单
    proxy = {
      default = "http://192.168.1.47:7900";
      noProxy = "127.0.0.1,localhost,internal.domain";
    };
  };

  # 系统时区设置（东八区）
  time.timeZone = "Asia/Shanghai";

  # ==========================================
  # 3. 硬件外设与桌面环境（后续可继续拆入 modules/nixos/）
  # ==========================================

  # --- 蓝牙服务 ---
  hardware.bluetooth = {
    # 启用 BlueZ 蓝牙协议栈支持（配合 bluetui 管理设备）
    enable = true;
    # 开机自动开启蓝牙适配器电源
    powerOnBoot = true;
  };

  # --- 音频服务（PipeWire） ---
  # 禁用传统 PulseAudio 服务（避免与 PipeWire 冲突）
  services.pulseaudio.enable = false;
  # 启用实时调度权限（降低音频延迟并防止爆音）
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # --- 电源模式管理 ---
  # 启用电源配置守护进程（提供 powerprofilesctl 切换省电/平衡/性能三档）
  services.power-profiles-daemon.enable = true;

  # --- Wayland 合成器 ---
  # 启用 Niri 滚动平铺式窗口管理器
  programs.niri.enable = true;

  # ==========================================
  # 4. 用户账户、远程服务与桌面软件包
  # ==========================================

  # --- 日常用户定义 ---
  users.users.${myvars.username} = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
  };

  # --- 远程访问服务 ---
  services.openssh.enable = true;

  # --- 桌面与外设专属软件包集 ---
  environment.systemPackages = with pkgs; [
    # 终端交互管理工具（无线网络与蓝牙 TUI）
    impala
    bluetui

    # Niri 桌面套件与浏览器（终端、启动器、状态栏、通知、壁纸与浏览器）
    kitty
    fuzzel
    waybar
    mako
    awww
    qutebrowser

    # 图像查看、视频播放与本地音乐生态（MPD 守护、终端客户端与控制工具）
    imv
    mpv
    mpd
    ncmpcpp
    mpc
  ];

  # ==========================================
  # 5. 系统状态基线
  # ==========================================

  # 初始安装状态基线版本（维持系统数据兼容性，切勿随意修改）
  system.stateVersion = "26.11";
}
