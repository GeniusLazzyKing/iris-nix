# =============================================================================
# I.R.I.S NIX — 网易云音乐终端客户端
# =============================================================================

{ config, pkgs, ... }:
{
  # Musicfox 切换主题时会用新文件替换配置链接，下次激活时恢复仓库中的主题。
  xdg.configFile."go-musicfox/config.toml" = {
    source = pkgs.replaceVars ./config.toml {
      musicDir = "${config.home.homeDirectory}/Music/go-musicfox";
    };
    force = true;
  };
}
