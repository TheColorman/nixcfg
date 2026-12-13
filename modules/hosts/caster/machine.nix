{
  self,
  ...
}:
{
  flake.clan = {
    machines.caster = {
      imports = with self.nixosModules; [
        caster-configuration
        caster-hardware-configuration
      ];

      nixpkgs.hostPlatform = "x86_64-linux";
      networking.hostName = "caster";
    };
    inventory.machines.caster.tags = [
      "client-int"
      "server-int"
    ];
  };
}
