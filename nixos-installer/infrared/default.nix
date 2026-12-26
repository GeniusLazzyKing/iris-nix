# I.R.I.S NIX — UV 构建一次，安装环境只需解压和校验
{
  image,
  runCommand,
  writeShellApplication,
  coreutils,
  gzip,
  openssh,
  qemu_kvm,
  shellcheck,
}:
let
  payload =
    runCommand "iris-infrared-payload"
      {
        nativeBuildInputs = [
          qemu_kvm
          gzip
        ];
      }
      ''
        mkdir -p "$out"
        qemu-img convert -O raw ${image}/*.qcow2 disk.raw
        stat -c %s disk.raw > "$out/size"
        sha256sum disk.raw | cut -d ' ' -f 1 > "$out/sha256"
        gzip -1nc disk.raw > "$out/disk.raw.gz"
      '';
in
writeShellApplication {
  name = "deploy-infrared";
  runtimeInputs = [
    coreutils
    openssh
  ];
  runtimeEnv = {
    IRIS_PAYLOAD = payload;
    IRIS_INSTALLER = ./install.sh;
  };
  text = builtins.readFile ./deploy.sh;
  # 整个目录可复制到另一台装有 Bash 和 OpenSSH 的机器，脱离 Nix 使用。
  passthru.offline = runCommand "iris-infrared-offline" { } ''
    ${shellcheck}/bin/shellcheck ${./deploy.sh} ${./install.sh}
    mkdir -p "$out"
    cp ${payload}/* "$out/"
    cp ${./install.sh} "$out/install.sh"
    cp ${./deploy.sh} "$out/deploy.sh"
    cp ${./README.md} "$out/README.md"
    cd "$out"
    sha256sum disk.raw.gz size sha256 deploy.sh install.sh README.md > SHA256SUMS
  '';
}
