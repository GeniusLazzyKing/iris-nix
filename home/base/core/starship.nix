# =============================================================================
# I.R.I.S NIX — Starship 跨平台终端提示符配置
# =============================================================================
#
# 文件用途:
#   Bash 保留 Gruvbox 菱形，Fish 使用 Dotfiles 的 Vi 模式指示符。
#   两份配置共用 Nerd Font 语言和系统图标。
#
# 系统定位:
#   属于跨平台核心命令行模块（home/base/core/starship.nix），
#   由角色清单（home/linux/gui.nix）导入；构建后自动生成 ~/.config/starship.toml。
#
# =============================================================================

{
  config,
  lib,
  pkgs,
  ...
}:
let
  fishConfig = "${config.xdg.configHome}/fish/starship.toml";
in
{
  programs.bash = {
    enable = true;
    # 从 Fish 进入交互式 Bash 时，恢复 Bash 自己的提示符。
    initExtra = lib.mkIf config.programs.fish.enable ''
      if [[ ''${STARSHIP_CONFIG:-} == "${fishConfig}" ]]; then
        export STARSHIP_CONFIG="${config.programs.starship.configPath}"
      fi
    '';
  };

  programs.fish.interactiveShellInit = lib.mkBefore ''
    set -gx STARSHIP_CONFIG "${fishConfig}"
    fish_vi_key_bindings
  '';

  # GeniusLazzyKing/Dotfiles@4859225 的 .config/fish/starship.toml。
  xdg.configFile."fish/starship.toml" = lib.mkIf config.programs.fish.enable {
    source = (pkgs.formats.toml { }).generate "fish-starship.toml" (
      config.programs.starship.settings
      // {
        character = {
          success_symbol = ''[\[I\]](bold blue)'';
          vimcmd_symbol = ''[\[N\]](bold white)'';
          vimcmd_visual_symbol = ''[\[V\]](bold yellow)'';
          vimcmd_replace_one_symbol = ''[\[r\]](bold purple)'';
          vimcmd_replace_symbol = ''[\[R\]](bold purple)'';
          error_symbol = ''[\[E\]](bold red) '';
        };
      }
    );
  };

  programs.starship = {
    enable = true;

    # ==========================================
    # starship.toml 核心配置（由 Home Manager 自动序列化为 TOML）
    # ==========================================
    settings = {
      # 关闭提示符前的空行，保持终端画面紧凑
      add_newline = false;

      # --- Bash 提示符状态 ---
      character = {
        success_symbol = "[◈](bold #fabd2f)";
        error_symbol = "[◈](bold #fb4934)";
      };
      # --- 目录与硬件状态图标 ---
      directory.read_only = " 󰌾";
      hostname.ssh_symbol = " ";
      memory_usage.symbol = "󰍛 ";
      package.symbol = "󰏗 ";

      # --- 版本控制与容器环境图标 ---
      fossil_branch.symbol = " ";
      git_branch.symbol = " ";
      git_commit.tag_symbol = "  ";
      hg_branch.symbol = " ";
      pijul_channel.symbol = " ";
      docker_context.symbol = " ";
      guix_shell.symbol = " ";
      nix_shell.symbol = " ";
      conda.symbol = " ";
      pixi.symbol = "󰏗 ";
      aws.symbol = "  ";
      gcloud.symbol = "  ";

      # --- 编程语言与构建工具图标 ---
      buf.symbol = " ";
      bun.symbol = " ";
      c.symbol = " ";
      cpp.symbol = " ";
      cmake.symbol = " ";
      crystal.symbol = " ";
      dart.symbol = " ";
      deno.symbol = " ";
      elixir.symbol = " ";
      elm.symbol = " ";
      fennel.symbol = " ";
      golang.symbol = " ";
      gradle.symbol = " ";
      haskell.symbol = " ";
      haxe.symbol = " ";
      java.symbol = " ";
      julia.symbol = " ";
      kotlin.symbol = " ";
      lua.symbol = " ";
      meson.symbol = "󰔷 ";
      nim.symbol = "󰆥 ";
      nodejs.symbol = " ";
      ocaml.symbol = " ";
      perl.symbol = " ";
      php.symbol = " ";
      python.symbol = " ";
      rlang.symbol = "󰟔 ";
      ruby.symbol = " ";
      rust.symbol = "󱘗 ";
      scala.symbol = " ";
      swift.symbol = " ";
      zig.symbol = " ";

      # --- 操作系统图标映射表 ---
      os.symbols = {
        Alpaquita = " ";
        Alpine = " ";
        AlmaLinux = " ";
        Amazon = " ";
        Android = " ";
        Arch = " ";
        Artix = " ";
        CachyOS = " ";
        CentOS = " ";
        Debian = " ";
        DragonFly = " ";
        Emscripten = " ";
        EndeavourOS = " ";
        Fedora = " ";
        FreeBSD = " ";
        Garuda = "󰛓 ";
        Gentoo = " ";
        HardenedBSD = "󰞌 ";
        Illumos = "󰈸 ";
        Kali = " ";
        Linux = " ";
        Mabox = " ";
        Macos = " ";
        Manjaro = " ";
        Mariner = " ";
        MidnightBSD = " ";
        Mint = " ";
        NetBSD = " ";
        NixOS = " ";
        Nobara = " ";
        OpenBSD = "󰈺 ";
        openSUSE = " ";
        OracleLinux = "󰌷 ";
        Pop = " ";
        Raspbian = " ";
        Redhat = " ";
        RedHatEnterprise = " ";
        RockyLinux = " ";
        Redox = "󰀘 ";
        Solus = "󰠳 ";
        SUSE = " ";
        Ubuntu = " ";
        Unknown = " ";
        Void = " ";
        Windows = "󰍲 ";
      };
    };
  };
}
