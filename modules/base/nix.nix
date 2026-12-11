# =============================================================================
# I.R.I.S NIX — Nix 引擎特性与下载加速配置
# =============================================================================

{
  pkgs,
  config,
  lib,
  ...
}:
{
  # 1. 声明局域网缓存开关（暂无内网缓存服务器时先默认关闭）
  options.modules.nix.lanCache.enable = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "是否优先使用家庭局域网 Nix 缓存服务器（暂无内网服务或外出时关闭）";
  };

  # 2. 实际生效的 Nix 引擎设置
  config.nix.settings = {
    # 全局开启新版 nix 命令与 Flakes 特性
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    # 下载加速镜像源（official cache.nixos.org 会自动排在最后兜底）
    substituters =
      lib.optionals config.modules.nix.lanCache.enable [
        # 以后小服务器搭好本地缓存服务后，取消下面注释并填入内网地址：
        # "http://192.168.1.xxx:5000"
      ]
      ++ [
        "https://mirrors.ustc.edu.cn/nix-channels/store"
        "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store"
      ];

    # 构建时优先使用缓存仓库里的现成成品包，避免本地重复编译
    builders-use-substitutes = true;
  };
}
