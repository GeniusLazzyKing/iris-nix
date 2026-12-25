# I.R.I.S NIX — 文件列表、文本预览和磁盘占用
{ pkgs, ... }:
{
  home.packages = [ pkgs.dust ];

  programs.eza = {
    enable = true;
    enableNushellIntegration = false;
    git = true;
    icons = "auto";
    theme = ./eza-theme.yml;
  };

  # 沿用 Arch 的常用缩写，递归统计只在长列表中启用。
  programs.bash.shellAliases = {
    l = "eza";
    ll = "eza -l --total-size";
    lla = "eza -la --total-size";
    tree = "eza -T";
  };

  programs.bat = {
    enable = true;
    config = {
      pager = "less -FR";
      theme = "gruvbox-dark";
    };
  };
}
