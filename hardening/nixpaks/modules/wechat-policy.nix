# I.R.I.S NIX — 微信的独立数据目录与沙箱权限
{
  config,
  lib,
  pkgs,
  sloth,
  ...
}:
{
  imports = [
    ./desktop-base.nix
    ./network.nix
  ];
  pasta.mode = "isolate";
  desktopIntegration.tray = true;
  portalGroups = {
    fileChooser = true;
    openUri = true;
    notifications = true;
    screenCast = true;
    camera = true;
    inputMethod = true;
  };
  bubblewrap = {
    sockets.x11 = true;
    # libdbus 需要 /etc/machine-id，用应用标识生成独立值。
    bind.ro = [
      [
        (toString (
          pkgs.writeText "wechat-machine-id" "${
            builtins.substring 0 32 (builtins.hashString "sha256" config.flatpak.appId)
          }\n"
        ))
        "/etc/machine-id"
      ]
    ];
    bind.rw = [
      sloth.xdgDocumentsDir
      sloth.xdgDownloadDir
    ];
    env = {
      # 微信把 .xwechat 和 xwechat_files 写在 HOME 下，放进应用私有数据目录。
      HOME = lib.mkForce (sloth.concat' sloth.xdgDataHome "/wechat");
      DISPLAY = sloth.envOr "DISPLAY" "";
      XAUTHORITY = sloth.envOr "XAUTHORITY" (sloth.concat' sloth.homeDir "/.Xauthority");
      XDG_DOCUMENTS_DIR = sloth.xdgDocumentsDir;
      XDG_DOWNLOAD_DIR = sloth.xdgDownloadDir;
      PATH = lib.makeBinPath [ pkgs.coreutils ];
    };
  };
}
