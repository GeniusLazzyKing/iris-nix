# I.R.I.S NIX — iris-uv 台式机
{ myvars, ... }:
{
  imports = [
    ./base.nix
    ./hardware-nvidia.nix
    ./hardware-bluetooth.nix
  ];

  services.sunshine.enable = true;
  # 让用户服务也能访问 GPU 渲染设备。
  users.users.${myvars.username}.extraGroups = [ "render" ];
}
