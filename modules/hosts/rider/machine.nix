{
  self,
  ...
}:
{
  flake.clan.machines.rider = {
    imports = with self.nixosModules; [
      rider-configuration
      rider-hardware-configuration
    ];

    nixpkgs.hostPlatform = "aarch64-linux";
    networking.hostName = "rider";
  };
}
