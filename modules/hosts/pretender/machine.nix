{
  self,
  ...
}:
{
  flake.clan = {
    machines.pretender = {
      imports = with self.nixosModules; [
        pretender-configuration
        pretender-hardware-configuration
      ];

      nixpkgs.hostPlatform = "x86_64-linux";
      networking.hostName = "pretender";
    };
    inventory.machines.pretender.tags = [
      "client-ext"
      "server-ext"
    ];
  };
}
