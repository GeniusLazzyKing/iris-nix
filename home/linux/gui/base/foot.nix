# =============================================================================
# I.R.I.S NIX — Foot 终端
# =============================================================================

{ lib, pkgs, ... }:
{
  home.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

  # 与 Niri 快捷键一样显式隐藏标题栏，已运行的服务也能直接使用。
  xdg.desktopEntries.foot = {
    name = "Foot";
    genericName = "Terminal";
    icon = "foot";
    exec = "${pkgs.foot}/bin/footclient -o csd.size=0";
    categories = [
      "System"
      "TerminalEmulator"
    ];
    settings.Keywords = "shell;prompt;command;commandline;";
  };

  # 合并 GeniusLazzyKing/Dotfiles@4859225 的 .config/foot 三份配置。
  programs.foot = {
    enable = true;
    server.enable = true;
    settings = {
      main = {
        # 独立窗口和服务端都使用 Bash。
        shell = lib.getExe pkgs.bashInteractive;
        # 让 footclient 和独立窗口共用 Niri 的 1terminal 规则。
        app-id = "foot";
        font = "JetBrainsMonoNL Nerd Font:size=10";
        locked-title = "yes";
      };
      # 即便 Niri 要求客户端绘制装饰，也不显示 Foot 标题栏。
      csd.size = 0;
      scrollback.lines = 16384;
      url.launch = "qutebrowser \${url}";

      key-bindings = {
        scrollback-up-half-page = "Control+k";
        scrollback-down-half-page = "Control+j";
        font-increase = "Control+plus Control+equal Control+KP_Add";
        font-decrease = "Control+minus Control+KP_Subtract";
        show-urls-launch = "Control+Shift+f";
        show-urls-copy = "Control+Shift+y";
        spawn-terminal = "Control+Shift+m";
        search-start = "Control+slash";
      };
      search-bindings = {
        find-prev = "Control+p";
        find-next = "Control+n";
        extend-char = "Control+l";
        extend-backward-char = "Control+h";
        extend-to-word-boundary = "Control+w";
        commit = "Return";
      };

      colors-dark = {
        alpha = 1;
        background = "282828";
        foreground = "ebdbb2";
        flash = "7f7f00";
        flash-alpha = "0.5";

        regular0 = "282828";
        regular1 = "cc241d";
        regular2 = "98971a";
        regular3 = "d79921";
        regular4 = "458588";
        regular5 = "b16286";
        regular6 = "689d6a";
        regular7 = "a89984";
        bright0 = "928374";
        bright1 = "fb4934";
        bright2 = "b8bb26";
        bright3 = "fabd2f";
        bright4 = "83a598";
        bright5 = "d3869b";
        bright6 = "8ec07c";
        bright7 = "ebdbb2";

        selection-foreground = "ebdbb2";
        selection-background = "458588";
        scrollback-indicator = "3c3836 d79921";
      };
    };
  };
}
