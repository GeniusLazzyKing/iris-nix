# =============================================================================
# I.R.I.S NIX — 桌面字体模块
# =============================================================================
#
# 文件用途:
#   提供桌面环境所需的等宽连字与图标中文字体（Maple Mono NF CN），
#   并通过自定义开关控制，避免无头服务器与轻量虚拟机安装多余字体。
#
# 系统定位:
#   位于 modules/nixos/，由 modules/nixos/default.nix 通过 scanPaths 自动加载；
#   默认关闭，需在桌面主机的配置中显式开启 modules.desktop.fonts.enable = true。
#
# =============================================================================

{
  pkgs,
  config,
  lib,
  ...
}:

let
  # 给桌面模块开关路径起个短外号，方便下方引用
  cfg = config.modules.desktop;
in
{
  # ==========================================
  # 1. 声明功能开关（options）
  # ==========================================

  # 造一个默认关闭（false）的开关，供各台主机按需开启
  options.modules.desktop = {
    fonts.enable = lib.mkEnableOption "桌面字体套件（Maple Mono NF CN）";
  };

  # ==========================================
  # 2. 按开关状态装入字体（config）
  # ==========================================

  # 仅当开关被设为 true 时，才将字体加入系统字体集
  config.fonts.packages =
    with pkgs;
    lib.mkIf cfg.fonts.enable [
      # --- 主力字体 ---
      # Maple Mono NF CN（内置 Nerd Fonts 图标、常用中日汉字与代码连字，未微调高分屏版）
      maple-mono.NF-CN-unhinted

      # --- 防豆腐块兜底字体（Noto 家族） ---
      noto-fonts # 覆盖常规西文与各类特殊符号
      noto-fonts-cjk-sans # 补齐完整中日韩字库与生僻字，兼作界面默认无衬线字体
      noto-fonts-color-emoji # 补齐彩色 Emoji 表情符号
    ];
}
