{

  # flake.nix — 声明输入依赖与输出路由的 Flake 入口文件。
  #
  #     ________  _________    _   _______  __
  #    /  _/ __ \/  _/ ___/   / | / /  _/ |/ /
  #    / // /_/ // / \__ \   /  |/ // / |   /
  #  _/ // _, _// / ___/ /  / /|  // / /   |
  # /___/_/ |_/___//____/  /_/ |_/___//_/|_|
  #
  # I.R.I.S NIX — 声明式系统配置 

  description = "iris-nix: declarative configuration for the I.R.I.S. multi-device system";

  inputs = {
    # 软件源版本（对应你当前的 26.11；如果想追最新软件，可改为 nixos-unstable）
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  outputs = { self, nixpkgs, ... }: {
    # 这里的 nixos 对应你的主机名（命令提示符里的 @nixos）
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./configuration.nix
      ];
    };
  };
}
