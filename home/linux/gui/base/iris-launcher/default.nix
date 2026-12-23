# I.R.I.S NIX — Niri 顶部应用启动器
{
  config,
  lib,
  pkgs,
  ...
}:
let
  python = pkgs.python3.withPackages (ps: [ ps.pygobject3 ]);
  bar = ../../waybar/conf;
  launcher = pkgs.stdenvNoCC.mkDerivation {
    name = "iris-launcher";
    dontUnpack = true;
    nativeBuildInputs = [
      pkgs.gobject-introspection
      pkgs.wrapGAppsHook3
    ];
    buildInputs = [
      pkgs.gtk3
      pkgs.gtk-layer-shell
    ];
    installPhase = ''
      mkdir -p $out/bin $out/share/iris-launcher
      cd $out/share/iris-launcher
      cp ${./launcher.py} launcher.py
      cp ${./style.css} style.css
      cp ${bar}/themes/gruvbox-dark.css ${bar}/assets/iris-prism.svg .
      cp ${bar}/assets/title-cap.svg arrow-symbolic.svg
      # 让 GIO 按桌面条目的 Terminal=true 调用 Kitty。
      makeWrapper ${python}/bin/python3 "$out/bin/iris-launcher" \
        --suffix PATH : "${lib.makeBinPath [ pkgs.xdg-terminal-exec ]}" \
        --add-flags "$out/share/iris-launcher/launcher.py"
    '';
  };
in
{
  config = lib.mkIf config.modules.desktop.niri.enable {
    home.packages = [ launcher ];
  };
}
