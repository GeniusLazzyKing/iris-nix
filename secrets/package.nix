# I.R.I.S NIX — 密钥和订阅管理入口
{
  writeShellApplication,
  python3,
  age,
  ragenix,
  git,
  nix,
}:
writeShellApplication {
  name = "iris-secrets";
  runtimeInputs = [
    age
    ragenix
    git
    nix
  ];
  text = ''
    exec ${python3}/bin/python3 -I ${./manage.py} "$@"
  '';
}
