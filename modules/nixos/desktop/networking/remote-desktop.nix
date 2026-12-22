# =============================================================================
# I.R.I.S NIX — 远程桌面与游戏串流
# =============================================================================
#
# 文件用途:
#   Linux 桌面共用 Moonlight Qt 客户端，按主机启用 Sunshine 服务端。
#
# 系统定位:
#   位于 modules/nixos/desktop/networking/，由同级 default.nix 自动扫描加载。
#   主机独立配置编码参数和显示器就绪检查。
#
# =============================================================================

{
  lib,
  pkgs,
  ...
}:
{
  # ==========================================
  # 1. 远程串流客户端
  # ==========================================

  environment.systemPackages = with pkgs; [
    moonlight-qt # Moonlight 图形客户端（连接 Sunshine）
  ];

  # ==========================================
  # 2. Sunshine 串流服务端
  # ==========================================

  # 首次在服务端打开 https://localhost:47990/ 设置账号，再从 Moonlight 配对。
  services.sunshine = {
    enable = lib.mkDefault false;
    autoStart = true;
    capSysAdmin = false;
    openFirewall = true;
    settings = {
      capture = "wlr";
      origin_web_ui_allowed = "pc"; # 管理页面仅允许本机访问
      # 局域网与广域网均要求加密串流。
      lan_encryption_mode = 2;
      wan_encryption_mode = 2;
    };
  };
}
