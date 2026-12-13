# =============================================================================
# I.R.I.S NIX — btop 系统资源监控器配置
# =============================================================================
#
# 文件用途:
#   通过 Home Manager 声明式安装 btop 并自动生成 ~/.config/btop/btop.conf，
#   统一使用 Gruvbox Dark 配色与透明背景，融入纯文本终端界面。
#
# 系统定位:
#   位于 home/base/btop.nix，由 home/base/default.nix 自动扫描加载；
#   所有启用 Home Manager 的设备均会共享此监控界面配置。
#
# =============================================================================

{ ... }:

{
  # ==========================================
  # 1. 启用 btop 与界面外观设置
  # ==========================================

  programs.btop = {
    # 启用 btop 并由 Home Manager 自动管理软件包与配置文件
    enable = true;

    # 对应生成 ~/.config/btop/btop.conf 中的各项参数
    settings = {
      # --- 配色主题（零外部依赖，直接读取 btop 自带主题库） ---
      # 可选值: "gruvbox_dark_v2" | "gruvbox_dark" | "gruvbox_material_dark"
      color_theme = "gruvbox_dark_v2";
      # --- 透明背景 ---
      # 关闭主题自带底色，直接透出终端（如 kitty）本身的 Gruvbox Dark 纯暗色背景
      theme_background = false;

      # --- 键位习惯 ---
      # 同时支持方向键与 Vim 风格按键（j/k 上下移动，h/l 切换标签），契合 Neovim 习惯
      vim_keys = true;
    };
  };
}
