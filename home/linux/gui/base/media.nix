# =============================================================================
# I.R.I.S NIX — Linux 桌面影音工具
# =============================================================================

{
  config,
  lib,
  pkgs,
  ...
}:
let
  # 只取 Dotfiles 的三份原文件。固定提交和散列，两台主机无需另行克隆。
  rev = "4859225b21d0e70cf9279519ae724dd78c28c532";
  dotfile =
    path: hash:
    pkgs.fetchurl {
      url = "https://raw.githubusercontent.com/GeniusLazzyKing/Dotfiles/${rev}/.config/${path}";
      inherit hash;
    };
  mpdConf = dotfile "mpd/mpd.conf" "sha256-NCT3VZ0OYFRZ1GaDV3Z267gZMgk1fnTRmp9xAZerQMo=";
in
{
  home.packages = with pkgs; [
    imv
    mpv
    mpc
    go-musicfox
  ];

  services.mpd = {
    enable = true;
    musicDirectory = "${config.home.homeDirectory}/Music";
    dataDir = "${config.xdg.configHome}/mpd";
  };

  # Home Manager 默认生成另一份 mpd.conf。直接使用原件，保留播放状态路径和双输出。
  systemd.user.services.mpd.Service.ExecStart =
    lib.mkForce "${config.services.mpd.package}/bin/mpd --no-daemon ${mpdConf}";

  programs.ncmpcpp = {
    enable = true;
    package = pkgs.ncmpcpp.override { visualizerSupport = true; };
    # 原配置已指定 mpd_music_dir，避免 Home Manager 再生成 config。
    mpdMusicDir = null;
  };

  xdg.configFile = {
    "mpd/mpd.conf".source = mpdConf;
    "ncmpcpp/config".source =
      dotfile "ncmpcpp/config" "sha256-1F7u2isKDjAGF5T+ToinDzoeF/nEa5kVVPLELr7mN2A=";
    "ncmpcpp/bindings".source =
      dotfile "ncmpcpp/bindings" "sha256-MrPkmn5m4DSi8GIcznYQ1dmt/dfHDAuxIdzeeDXxX5c=";
  };
}
