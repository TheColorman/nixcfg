{
  self,
  inputs,
  ...
}:
{
  flake.clan = {
    machines.lancer = {
      imports = with self.nixosModules; [
        inputs.disko.nixosModules.disko

        lancer-configuration
        lancer-disko-config
      ];

      nixpkgs.hostPlatform = "x86_64-linux";
      networking.hostName = "lancer";
    };
    inventory.machines.lancer.tags = [ "client-int" ];
  };
}
