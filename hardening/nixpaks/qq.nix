# I.R.I.S NIX — QQ 沙箱与桌面入口
{
  lib,
  qq,
  mkNixPak,
  buildEnv,
  makeDesktopItem,
  ...
}:

let
  appId = "com.qq.QQ";

  wrapped = mkNixPak {
    config =
      { sloth, ... }:
      {
        app = {
          package = qq;
          binPath = "bin/qq";
        };
        flatpak.appId = appId;

        imports = [
          ./modules/desktop-base.nix
          ./modules/network.nix
        ];

        portalGroups = {
          fileChooser = true;
          openUri = true;
          notifications = true;
          screenCast = true;
          camera = true;
          inhibit = true;
          inputMethod = true;
        };
        desktopIntegration = {
          notifications = true;
          tray = true;
          mpris = true;
          accessibility = true;
        };

        bubblewrap = {
          # QQ 用 Wayland 绘制窗口，但复制仍会访问 X11 剪贴板。
          sockets.x11 = true;
          env = {
            DISPLAY = sloth.envOr "DISPLAY" "";
            XAUTHORITY = sloth.envOr "XAUTHORITY" (sloth.concat' sloth.homeDir "/.Xauthority");
          };
          bind.rw = [
            sloth.xdgDocumentsDir
            sloth.xdgDownloadDir
            sloth.xdgMusicDir
            sloth.xdgVideosDir
            sloth.xdgPicturesDir
          ];
        };
      };
  };
  exePath = lib.getExe wrapped.config.script;
in
buildEnv {
  inherit (wrapped.config.script) name meta passthru;
  paths = [
    wrapped.config.script
    (makeDesktopItem {
      name = appId;
      desktopName = "QQ";
      genericName = "QQ Boxed";
      comment = "Tencent QQ, also known as QQ, is an instant messaging software service and web portal developed by the Chinese technology company Tencent.";
      exec = "${exePath} %U";
      terminal = false;
      icon = "${qq}/share/icons/hicolor/512x512/apps/qq.png";
      startupNotify = true;
      startupWMClass = "QQ";
      type = "Application";
      categories = [
        "InstantMessaging"
        "Network"
      ];
      extraConfig = {
        X-Flatpak = appId;
      };
    })
  ];
}
