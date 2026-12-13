{
  self,
  ...
}:
{
  flake.clan = {
    machines.saber = {
      imports = with self.nixosModules; [
        saber-configuration
        saber-hardware-configuration
      ];

      nixpkgs.hostPlatform = "x86_64-linux";
      networking.hostName = "saber";
    };
    inventory.machines.saber.tags = [
      "client-int"
      "server-int"
    ];
  };
}
