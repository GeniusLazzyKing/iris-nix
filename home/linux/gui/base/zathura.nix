# I.R.I.S NIX — 沿用 Arch 的阅读配色、缩放和翻页键
{
  programs.zathura = {
    enable = true;
    extraConfig = builtins.readFile ./zathurarc;
  };
}
