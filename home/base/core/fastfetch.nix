# =============================================================================
# I.R.I.S NIX — Fastfetch 终端系统信息展示
# =============================================================================
#
# 文件用途:
#   通过 Home Manager 生成 ~/.config/fastfetch/config.jsonc，统一管理
#   I.R.I.S 原徽、Gruvbox 配色以及硬件与软件信息的分栏布局。
#
# 系统定位:
#   位于 home/base/core/fastfetch.nix，由同级 default.nix 自动扫描加载；
#   Fastfetch 软件包由 modules/base/packages.nix 统一安装。
#
# =============================================================================

{ ... }:

{
  # ==========================================
  # 1. Fastfetch 用户配置（JSONC）
  # ==========================================

  xdg.configFile."fastfetch/config.jsonc".text = ''
    {
        "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
        // =============================================================================
        // I.R.I.S FASTFETCH — 终端标识与系统信息
        // =============================================================================
        //
        // 文件用途:
        //   在终端左侧绘制 I.R.I.S 原徽，右侧分栏展示硬件与软件信息。
        //
        // 系统定位:
        //   位于 ~/.config/fastfetch/，由 Fastfetch 直接读取；
        //   使用内嵌 Unicode 字符画，沿用 Kitty 的 Gruvbox 配色。
        //
        // =============================================================================

        // ==========================================
        // 1. I.R.I.S 原徽与字标
        // ==========================================

        "logo": {
            "type": "data",
            "source": "                     $1▄  ▄\n                    $1▄█  █▄\n                   $1███  ███\n                  $1████  ████\n                 $1█████  █████\n               $1▄██████  ██████▄\n              $1▄███████  ███████▄\n             $1▄████████  ████████▄\n            $1██████████  ██████████\n           $1███████████  ███████████\n          $1████████████  ████████████\n        $1▄█████████████  █████████████▄\n       $1▄██████████████  ██████████████▄\n      $1▄███████████████  ███████████████▄\n         $1▀▀███████████  ███████████▀▀\n              $1▀▀██████  ██████▀▀\n                  $1▀▀▀█  █▀▀▀\n\n\n             $1I  $3.  $1R  $3.  $1I  $3.  $1S",

            // 主体与字母使用正文米白色，字母间的圆点使用暗金色
            "color": {
                "1": "#ebdbb2",
                "3": "#d79921"
            },
            "position": "left",

            // 原徽最宽 40 列，右侧留出 7 列，保持信息栏原有起始位置
            "padding": {
                "top": 0,
                "left": 0,
                "right": 7
            },
            "printRemaining": true
        },

        // ==========================================
        // 2. 信息栏布局与软硬件清单
        // ==========================================

        "display": {
            "separator": "",
            "constants": [
                "──────────────"
            ],
            "key": {
                "width": 10
            }
        },
        "modules": [
            // 多屏合并显示分辨率与刷新率，核显和独显各占一行
            {
                "type": "custom",
                "format": "{#90}┌{$1} Hardware {$1}{$1}┐{#}"
            },
            {
                "key": "Host",
                "type": "host",
                "keyColor": "32",
                "format": "{version}"
            },
            {
                "key": "Display",
                "type": "display",
                "keyColor": "32",
                "compactType": "original-with-refresh-rate"
            },
            {
                "key": "CPU",
                "type": "cpu",
                "keyColor": "32",
                "showPeCoreCount": true
            },
            {
                "key": "GPU {index}",
                "type": "gpu",
                "keyColor": "32",
                "format": "{vendor} {name}"
            },
            {
                "key": "Memory",
                "type": "memory",
                "keyColor": "32"
            },
            {
                "key": "/",
                "type": "disk",
                "keyColor": "32",
                "folders": "/"
            },
            {
                "key": "/home",
                "type": "disk",
                "keyColor": "32",
                "folders": "/home"
            },
            {
                "type": "custom",
                "format": "{#90}└{$1}────────────────────────{$1}┘{#}"
            },

            // 显示系统与当前会话信息，兼顾 Niri 桌面、SSH 和本机 TTY
            {
                "type": "custom",
                "format": "{#90}┌{$1} Software {$1}{$1}┐{#}"
            },
            {
                "key": "OS",
                "type": "os",
                "keyColor": "33"
            },
            {
                "key": "Kernel",
                "type": "kernel",
                "keyColor": "33"
            },
            {
                "key": "Init",
                "type": "initsystem",
                "keyColor": "33"
            },
            {
                "key": "Uptime",
                "type": "uptime",
                "keyColor": "33"
            },
            {
                "key": "Packages",
                "type": "packages",
                "keyColor": "33"
            },
            {
                "key": "Session",
                "type": "command",
                "keyColor": "33",
                "text": "if [ -n \"$XDG_CURRENT_DESKTOP\" ]; then printf \"%s\" \"$XDG_CURRENT_DESKTOP\"; if [ -n \"$WAYLAND_DISPLAY\" ]; then printf \" (Wayland)\"; fi; elif [ -n \"$SSH_CONNECTION\" ]; then echo SSH; else echo TTY; fi"
            },
            {
                "key": "Terminal",
                "type": "terminal",
                "keyColor": "33"
            },
            {
                "key": "Shell",
                "type": "shell",
                "keyColor": "33"
            },
            {
                "type": "custom",
                "format": "{#90}└{$1}────────────────────────{$1}┘{#}"
            }
        ]
    }
  '';
}
