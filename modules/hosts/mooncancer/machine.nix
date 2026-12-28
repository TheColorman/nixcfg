{
  self,
  ...
}:
{
  flake.clan = {
    machines.mooncancer = {
      imports = with self.nixosModules; [
        mooncancer-configuration
      ];

      nixpkgs.hostPlatform = "x86_64-linux";
      networking.hostName = "mooncancer";
    };
    inventory.machines.mooncancer.tags = [
      "client-ext"
      "server-ext"
      "wsl"
    ];
  };
}
