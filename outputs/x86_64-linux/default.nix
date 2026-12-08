{
  inputs,
  system,
  genSpecialArgs,
  ...
}:
{
  nixosConfigurations = {
    crimson = inputs.nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = genSpecialArgs system;
      modules = [
        ../../hosts/crimson
      ];
    };
  };

  colmena = { };
  packages = { };
  evalTests = { };
}
