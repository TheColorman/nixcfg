{
  self,
  ...
}:
{
  flake.clan = {
    machines.archer = {
      imports = with self.nixosModules; [
        archer-configuration
        archer-hardware-configuration
      ];

      nixpkgs.hostPlatform = "x86_64-linux";
      networking.hostName = "archer";
    };
    inventory.machines.archer.tags = [ "client-int" ];
  };
}
