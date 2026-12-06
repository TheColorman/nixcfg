{
  inputs,
  self,
  ...
}:
{
  flake.nixosConfigurations.caster = inputs.nixpkgs-stable.lib.nixosSystem {
    modules = with self.nixosModules; [
      caster-configuration
      caster-hardware-configuration

      {
        nixpkgs.hostPlatform = "x86_64-linux";
        networking.hostName = "caster";
      }
    ];
    # Pass inputs, but override to stable
    specialArgs."resolvedInputs" =
      inputs
      // (with inputs; {
        nixpkgs = nixpkgs-stable;
        home-manager = home-manager-stable;
        stylix = stylix-stable;
      });
  };
}
