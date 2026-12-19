# =============================================================================
# I.R.I.S NIX — Linux 图形桌面输入法框架（Fcitx5）
# =============================================================================
#
# 文件用途:
#   启用 Fcitx5 的 Wayland 前端，统一管理美式键盘、中州韵（Rime）
#   的排列顺序与中英文切换快捷键。
#
# 系统定位:
#   位于 home/linux/gui/base/fcitx5/，由上级目录的 default.nix 自动扫描加载。
#   中文引擎与微软双拼方案由 home/base/gui/rime/ 统一配置。
#
# =============================================================================

{ pkgs, ... }:

{
  # ==========================================
  # 1. 输入法框架与桌面环境集成
  # ==========================================

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";

    # --- 启用 Wayland 原生输入法前端（适配 Niri 桌面） ---
    fcitx5.waylandFrontend = true;

    # --- 基础扩展组件 ---
    # Home Manager 会将此处的列表与 Rime 模块声明的中文引擎合并
    fcitx5.addons = with pkgs; [
      qt6Packages.fcitx5-configtool # 图形化输入法配置工具
      fcitx5-gtk # GTK 应用输入法支持
    ];
  };

  # ==========================================
  # 2. 输入法分组与全局切换快捷键
  # ==========================================

  # Fcitx5 运行时可能重写下面两个文件，重新应用配置时由 Home Manager 恢复仓库版本
  xdg.configFile = {
    # --- 中英文输入法列表（美式键盘 + Rime） ---
    "fcitx5/profile" = {
      source = ./profile;
      force = true;
    };

    # --- 清空备用切换键，避免单击左 Shift 时误切输入法 ---
    # 保留默认的 Ctrl + 空格切换输入法，右 Shift 交由 Rime 处理
    "fcitx5/config" = {
      text = ''
        [Hotkey/AltTriggerKeys]
      '';
      force = true;
    };
  };
}
