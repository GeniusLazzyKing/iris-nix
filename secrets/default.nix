# I.R.I.S NIX — 直接从工作树运行工具，沿用根 Flake 锁定的 nixpkgs
let
  inherit ((builtins.getFlake (toString ../.)).inputs) nixpkgs;
in
{
  default = nixpkgs.legacyPackages.${builtins.currentSystem}.callPackage ./package.nix { };
}
