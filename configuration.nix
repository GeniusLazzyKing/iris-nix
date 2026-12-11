# ==============================================================================
# I.R.I.S NIX — 系统核心声明式配置
# ==============================================================================
#
# 文件用途:
#   定义主机引导加载、网络与代理、蓝牙与 PipeWire 音频、Niri 桌面环境、
#   用户账户、远程服务以及全局系统软件包集。
#
# 系统定位:
#   单节点 NixOS（crimson）的核心配置模块，由 flake.nix 直接加载；保持精简、
#   纯净的底层架构，后续可按功能拆分为独立子模块。
#
# ==============================================================================

{
  config,
  lib,
  pkgs,
  ...
}:

{
  # ==========================================
  # 1. 硬件模块与系统引导
  # ==========================================

  imports = [
    # 硬件扫描生成的磁盘挂载与内核驱动配置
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

  # --- 主机名、无线网络与时区 ---
  # 定义当前节点主机名
  networking.hostName = "crimson";
  # 启用纯 iwd 无线守护进程（配合 impala 管理网络连接）
  networking.wireless.iwd.enable = true;
  # 系统时区设置（东八区）
  time.timeZone = "Asia/Shanghai";

  # --- 全局网络代理 ---
  # 系统级默认 HTTP/HTTPS 代理地址
  networking.proxy.default = "http://192.168.1.47:7900";
  # 直连白名单（本地回环与内网域名不走代理）
  networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # ==========================================
  # 3. 硬件外设与桌面环境
  # ==========================================

  # --- 蓝牙服务 ---
  # 启用 BlueZ 蓝牙协议栈支持（配合 bluetui 管理设备）
  hardware.bluetooth.enable = true;
  # 开机自动开启蓝牙适配器电源
  hardware.bluetooth.powerOnBoot = true;

  # --- 音频服务（PipeWire） ---
  # 禁用传统 PulseAudio 服务（避免与 PipeWire 音频层冲突）
  services.pulseaudio.enable = false;
  # 启用实时调度权限（降低音频延迟并防止爆音）
  security.rtkit.enable = true;
  services.pipewire = {
    # 启用 PipeWire 多媒体与音频路由服务
    enable = true;
    # 启用 ALSA 底层音频接口与 32 位应用兼容
    alsa.enable = true;
    alsa.support32Bit = true;
    # 启用 PulseAudio 接口兼容层（适配桌面应用与浏览器）
    pulse.enable = true;
  };

  # --- 电源模式管理 ---
  # 启用电源配置守护进程（提供 powerprofilesctl 切换省电/平衡/性能三档）
  services.power-profiles-daemon.enable = true;

  # --- Wayland 合成器 ---
  # 启用 Niri 滚动平铺式窗口管理器
  programs.niri.enable = true;

  # ==========================================
  # 4. 用户账户、系统服务与软件包
  # ==========================================

  # --- 日常用户定义 ---
  users.users.zzy = {
    # 创建标准交互式用户并分配家目录
    isNormalUser = true;
    # 加入 wheel 组以赋予 sudo 提权权限
    extraGroups = [ "wheel" ];
  };

  # --- 远程访问服务 ---
  # 启用 OpenSSH 服务端守护进程
  services.openssh.enable = true;

  # --- 系统级软件包集 ---
  environment.systemPackages = with pkgs; [
    # 编辑器、版本控制与基础 CLI 工具
    neovim
    git
    wget
    curl
    nixfmt

    # 系统资源监控与信息查看
    btop
    fastfetch

    # 终端交互管理工具（网络、蓝牙与 Git TUI）
    impala
    bluetui
    lazygit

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
  # 5. Nix 引擎与系统状态基线
  # ==========================================

  # 启用新版 nix 命令行与 Flakes 实验特性
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # 初始安装状态基线版本（维持系统数据兼容性，切勿随意修改）
  system.stateVersion = "26.11";
}
