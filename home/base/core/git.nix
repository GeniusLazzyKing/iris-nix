# I.R.I.S NIX — Lazygit 的 Gruvbox 配色与编辑器
{
  programs.lazygit = {
    enable = true;
    enableBashIntegration = false;
    settings = {
      gui = {
        theme = {
          activeBorderColor = [
            "#fabd2f"
            "bold"
          ];
          inactiveBorderColor = [ "#ebdbb2" ];
          optionsTextColor = [ "#83a598" ];
          selectedLineBgColor = [ "#3c3836" ];
          cherryPickedCommitBgColor = [ "#504945" ];
          cherryPickedCommitFgColor = [ "#8ec07c" ];
          unstagedChangesColor = [ "#fb4934" ];
          defaultFgColor = [ "#ebdbb2" ];
          searchingActiveBorderColor = [ "#fabd2f" ];
          authorColors."*" = "#d3869b";
        };
        showBottomLine = false;
        border = "rounded";
        nerdFontsVersion = "3";
        spinner.frames = [
          "⣾"
          "⣽"
          "⣻"
          "⢿"
          "⡿"
          "⣟"
          "⣯"
          "⣷"
        ];
      };
      # 从独立终端或 SSH 打开时也能编辑，无需已有的 Neovim 服务。
      os.editPreset = "nvim";
    };
  };
  programs.bash.shellAliases.lg = "lazygit";
}
