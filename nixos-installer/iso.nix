# I.R.I.S NIX — 离线安装介质。不会在启动时自动改写磁盘。
{
  lib,
  modulesPath,
  pkgs,
  target,
  myvars,
  ...
}:
let
  inherit (target.config.system) build;
  installer = pkgs.writeScriptBin "iris-install" (
    "#!${pkgs.python3}/bin/python3 -I\n"
    +
      builtins.replaceStrings
        [ "@system@" "@disko@" "@mkpasswd@" "@user@" ]
        [
          "${build.toplevel}"
          "${lib.getExe build.destroyFormatMount}"
          "${pkgs.mkpasswd}/bin/mkpasswd"
          myvars.username
        ]
        (builtins.readFile ./install.py)
  );
in
{
  imports = [ (modulesPath + "/installer/cd-dvd/installation-cd-minimal.nix") ];
  # 与目标系统使用相同的内核，兼顾 X870E 硬件支持。
  boot.kernelPackages = target.config.boot.kernelPackages;
  boot.supportedFilesystems.zfs = lib.mkForce false;
  boot.kernelParams = [
    "console=ttyS0,115200n8"
    "console=tty0"
  ];
  isoImage.squashfsCompression = "zstd -Xcompression-level 3";
  image.baseName = lib.mkForce "iris-uv-installer";
  environment.systemPackages = [ installer ];
  environment.etc."iris-uv-installer".text = "iris-uv\n";
  services.getty.helpLine = lib.mkAfter ''
    I.R.I.S NIX | iris-uv | offline installer
    Run 'sudo iris-install' for a read-only disk check.
    Installation NEVER starts automatically.
  '';
}
