# =============================================================================
# I.R.I.S NIX — Starship 跨平台终端提示符配置
# =============================================================================
#
# 文件用途:
#   配置 Starship 命令行提示符，完整迁移自定义 Vi 模式指示符（[I]/[N]/[V]/[E]）
#   与全套 Nerd Font 语言/系统图标，并自动集成到用户 Shell 中。
#
# 系统定位:
#   属于跨平台核心命令行模块（home/base/core/starship.nix），
#   由角色清单（home/linux/gui.nix）导入；构建后自动生成 ~/.config/starship.toml。
#
# =============================================================================

{ ... }:

{
  # 确保 Home Manager 接管 ~/.bashrc，从而自动注入 starship 初始化脚本
  programs.bash.enable = true;

  programs.starship = {
    enable = true;

    # ==========================================
    # starship.toml 核心配置（由 Home Manager 自动序列化为 TOML）
    # ==========================================
    settings = {
      # 关闭提示符前的空行，保持终端画面紧凑
      add_newline = false;

      # --- 提示符状态与 Vi 模式字符 ---
      # 注意：Nix 双引号字符串内需用 \\ 转义，生成 TOML 后即为 '[\[I\]](bold blue)'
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
