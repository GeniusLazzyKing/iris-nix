# =============================================================================
# I.R.I.S NIX — Linux 桌面浏览器
# =============================================================================

{ lib, ... }:
let
  downloadDir = "Downloads/Browser";

  # 沿用 iris-crimson 的 Gruvbox 配色，主题随 config.py 一起生成。
  bg0 = "#282828";
  bg1 = "#3c3836";
  bg2 = "#504945";
  bg3 = "#665c54";
  bg4 = "#7c6f64";
  fg0 = "#fbf1c7";
  fg1 = "#ebdbb2";
  fg2 = "#d5c4a1";
  fg3 = "#bdae93";
  fg4 = "#a89984";
  red = "#fb4934";
  green = "#b8bb26";
  yellow = "#fabd2f";
  blue = "#83a598";
  purple = "#d3869b";
  aqua = "#8ec07c";
  orange = "#fe8019";

  pair = fg: bg: { inherit fg bg; };
  message = fg: bg: {
    inherit fg bg;
    border = bg;
  };
  selectedTab = pair fg2 bg0;
  pinnedTab = pair bg2 green;
in
{
  # qutebrowser 加载配置时会检查下载目录，首次激活也要在重载前创建。
  home.activation.qutebrowserDownloads =
    lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ]
      ''
        run mkdir -p -- "$HOME/${downloadDir}"
      '';

  programs.qutebrowser = {
    enable = true;
    # 仅接管配置，书签、quickmarks 和会话继续由浏览器写入。
    loadAutoconfig = false;
    settings = {
      session.lazy_restore = true;
      tabs.show = "never";
      zoom.default = 100;
      zoom.levels = [
        "25%"
        "33%"
        "50%"
        "67%"
        "75%"
        "90%"
        "100%"
        "125%"
        "133%"
        "150%"
        "175%"
        "200%"
      ];
      fonts.web.size.default = 13;
      fonts.default_size = "10pt";
      statusbar.widgets = [
        "progress"
        "keypress"
        "url"
        "scroll"
        "history"
        "tabs"
      ];
      content.fullscreen.window = true;
      window.hide_decoration = true;
      url.start_pages = "www.bing.com";
      url.default_page = "www.bing.com";
      scrolling.smooth = true;
      content.blocking.enabled = true;
      downloads.location.directory = "~/${downloadDir}";
      downloads.position = "bottom";
      completion.shrink = true;
      completion.use_best_match = true;

      colors = {
        webpage = {
          bg = "#1d2021";
          darkmode.enabled = true;
          darkmode.policy.images = "never";
        };
        completion = {
          fg = [
            fg1
            aqua
            yellow
          ];
          odd.bg = bg0;
          even.bg = bg0;
          category = {
            fg = blue;
            bg = bg1;
            border.top = bg1;
            border.bottom = bg1;
          };
          item.selected = {
            fg = fg0;
            bg = bg4;
            border.top = bg2;
            border.bottom = bg2;
            match.fg = orange;
          };
          match.fg = orange;
          scrollbar = pair fg0 bg1;
        };
        contextmenu = {
          disabled = pair fg3 bg3;
          menu = pair fg2 bg0;
          selected = pair fg2 bg2;
        };
        downloads = {
          bar.bg = bg0;
          start = pair bg0 blue;
          stop = pair bg0 aqua;
          error.fg = red;
        };
        hints = {
          fg = bg0;
          bg = "rgba(250, 189, 47, 0.9)";
          match.fg = bg4;
        };
        keyhint = {
          fg = fg4;
          suffix.fg = fg0;
          bg = bg0;
        };
        messages = {
          error = message bg0 red;
          warning = message bg0 purple;
          info = message fg2 bg0;
        };
        prompts = {
          fg = fg2;
          border = "1px solid ${bg1}";
          bg = bg3;
          selected.bg = bg2;
        };
        statusbar = {
          normal = pair fg2 bg0;
          insert = pair bg0 blue;
          passthrough = pair bg0 "#458588";
          private = pair orange bg0;
          command = pair fg3 bg1 // {
            private = pair orange bg1;
          };
          caret = pair bg0 orange // {
            selection = pair bg0 orange;
          };
          progress.bg = blue;
          url = {
            fg = fg4;
            error.fg = "#cc241d";
            hover.fg = orange;
            success.http.fg = red;
            success.https.fg = fg0;
            warn.fg = purple;
          };
        };
        tabs = {
          bar.bg = bg0;
          indicator = {
            start = blue;
            stop = aqua;
            error = red;
          };
          odd = pair fg2 bg2;
          even = pair fg2 bg3;
          selected.odd = selectedTab;
          selected.even = selectedTab;
          pinned.odd = pinnedTab;
          pinned.even = pinnedTab;
          pinned.selected.odd = selectedTab;
          pinned.selected.even = selectedTab;
        };
      };
    };

    keyBindings.normal = {
      cs = "config-source";
      zi = "zoom-in";
      zo = "zoom-out";
      si = "hint images download";
      gp = "open -p";
    };
  };
}
