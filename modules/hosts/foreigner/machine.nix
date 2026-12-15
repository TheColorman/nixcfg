{
  self,
  ...
}:
{
  flake.clan = {
    machines.foreigner = {
      imports = with self.nixosModules; [
        foreigner-configuration
      ];

      nixpkgs.hostPlatform = "x86_64-linux";
      networking.hostName = "foreigner";
    };
    inventory.machines.foreigner.tags = [
      "client-ext"
      "wsl"
    ];
  };
}
