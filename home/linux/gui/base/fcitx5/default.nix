# =============================================================================
# I.R.I.S NIX — Linux 图形桌面输入法框架（Fcitx5）
# =============================================================================
#
# 文件用途:
#   启用 Fcitx5 的 Wayland 前端，统一管理美式键盘、中州韵（Rime）
#   的排列顺序、中英文切换快捷键与 Gruvbox 深色候选窗口。
#
# 系统定位:
#   位于 home/linux/gui/base/fcitx5/，由上级目录的 default.nix 自动扫描加载。
#   中文引擎与微软双拼方案由 home/base/gui/rime/ 统一配置。
#
# =============================================================================

{ pkgs, ... }:

let
  # --- 固定 Gruvbox 主题版本，避免上游配色变动影响桌面外观 ---
  gruvbox = pkgs.fetchFromGitHub {
    owner = "ayamir";
    repo = "fcitx5-gruvbox";
    rev = "80bd3ab4c723fc6fcc4a222b6cede6f8337eedda";
    hash = "sha256-UZc6UTpodxP3pJ6q58FZsJaHr1Wwl/NLYYmo22QYmNk=";
  };

  themeName = "Gruvbox-Dark";
in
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

  # Fcitx5 运行时可能重写配置文件，重新应用配置时由 Home Manager 恢复仓库版本
  xdg.configFile = {
    # --- 中英文输入法列表（美式键盘 + Rime） ---
    "fcitx5/profile" = {
      source = ./profile;
      force = true;
    };

    # --- 清空备用切换键，避免 Fcitx5 与 Rime 同时响应左 Shift ---
    # 保留默认的 Ctrl + 空格切换输入法，左 Shift 交由 Rime 处理
    "fcitx5/config" = {
      text = ''
        [Hotkey/AltTriggerKeys]

        [Behavior]
        PreeditEnabledByDefault=True
      '';
      force = true;
    };

    # --- 行内预编辑（拼音跟随正文光标，候选窗口只列出候选词） ---
    # 应用不支持行内预编辑时，Rime 会自动把拼音显示在候选窗口内
    "fcitx5/conf/rime.conf".text = ''
      PreeditMode=Composing text
    '';

    # --- 固定候选窗口配色，避免系统深浅模式或强调色覆盖主题 ---
    "fcitx5/conf/classicui.conf".text = ''
      Theme=${themeName}
      UseDarkTheme=False
      UseAccentColor=False
    '';
  };

  # ==========================================
  # 3. 候选窗口与菜单主题（Gruvbox Dark）
  # ==========================================

  # --- 普通候选字沿用 Gruvbox 正文的米白色，选中项保留金色高亮 ---
  xdg.dataFile."fcitx5/themes/${themeName}".source = pkgs.runCommandLocal themeName { } ''
    theme="${gruvbox}/${themeName}"
    mkdir -p "$out"
    ln -s "$theme"/*.png "$out/"
    substitute "$theme/theme.conf" "$out/theme.conf" \
      --replace-fail "NormalColor=#d79921" "NormalColor=#ebdbb2"
  '';
}
