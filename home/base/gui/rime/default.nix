# =============================================================================
# I.R.I.S NIX — 中州韵中文输入方案（Rime + 微软双拼）
# =============================================================================
#
# 文件用途:
#   复用官方 Rime 方案与词库，统一管理微软双拼键位、简繁切换与中文标点。
#
# 系统定位:
#   位于 home/base/gui/rime/，由 home/base/gui/default.nix 自动扫描加载。
#   Linux 桌面通过 Fcitx5 接入中文引擎，输入法框架由 home/linux/gui/base/fcitx5/ 管理。
#
# =============================================================================

{ lib, pkgs, ... }:

let
  # --- 官方输入方案与基础词库 ---
  # 微软双拼使用朙月拼音词库，笔画反查数据也由同一个软件包提供
  rime-data = pkgs.rime-data;

  # --- 启用的方案清单与个人输入习惯 ---
  settings = ./default.custom.yaml;
  custom = ./double_pinyin_mspy.custom.yaml;
in
lib.mkMerge [
  # ==========================================
  # 1. Linux 桌面（Fcitx5 + Rime）
  # ==========================================

  (lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    # --- 为 Fcitx5 加载 Rime 中文输入引擎 ---
    i18n.inputMethod.fcitx5.addons = [
      (pkgs.fcitx5-rime.override { rimeDataPkgs = [ rime-data ]; })
    ];

    # --- 仅接管两个配置文件，保留 Rime 自动生成的个人词频与学习记录 ---
    xdg.dataFile = {
      "fcitx5/rime/default.custom.yaml".source = settings;
      "fcitx5/rime/double_pinyin_mspy.custom.yaml".source = custom;
    };
  })
]
