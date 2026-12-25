# I.R.I.S NIX — Newsboat 订阅阅读与 NeoMutt 本地配置
{ lib, pkgs, ... }:
{
  home.packages = [
    pkgs.newsboat
    pkgs.neomutt
  ];

  xdg.configFile = {
    "newsboat/config".text = ''
      color listnormal_unread color11 default
      color listfocus color0 color7
      color listfocus_unread color0 color7
      color info color15 color0
      color article default default
      datetime-format "%Y-%m-%d"

      bind-key h quit
      bind-key j down
      bind-key k up
      bind-key l open
      bind-key g home
      bind-key G end
      bind-key S save-all
      bind-key ^p halfpageup
      bind-key ^n halfpagedown
      bind-key m mark-feed-read
      save-path ~/Documents/newsboat
      browser "${pkgs.w3m}/bin/w3m %u"
    '';

    "neomutt/neomuttrc".text = ''
      set editor = "nvim"
      set sort = reverse-date
      set sort_aux = last-date-received
      set sidebar_width = 18
      set sidebar_visible
      set sidebar_short_path
      set sidebar_folder_indent
      set sidebar_format = "%B %* [%?N?%N / ?%S]"
      set mail_check_stats
      set mailcap_path = ~/.config/neomutt/mailcap
      auto_view text/html
      source "~/.config/neomutt/keybinds"
      source "~/.config/neomutt/account1"
    '';
    "neomutt/keybinds".source = ./neomutt-keybinds;
    "neomutt/mailcap".text = ''
      text/html; ${pkgs.w3m}/bin/w3m -dump -T text/html; copiousoutput
      image/*; imv %s
      video/*; mpv --loop %s
      audio/*; mpv --loop --audio-display=no %s
      application/pdf; zathura %s
      application/epub+zip; zathura %s
    '';
  };

  # 仅在首次缺少文件时写入公开订阅和空账号，个人修改不进入 Nix store。
  home.activation.initReadingFiles = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    if [[ ! -e "$HOME/.config/newsboat/urls" && ! -L "$HOME/.config/newsboat/urls" ]]; then
      run install -m 600 ${./newsboat-urls} "$HOME/.config/newsboat/urls"
    fi
    if [[ ! -e "$HOME/.config/neomutt/account1" && ! -L "$HOME/.config/neomutt/account1" ]]; then
      run install -m 600 /dev/null "$HOME/.config/neomutt/account1"
    fi
  '';
}
