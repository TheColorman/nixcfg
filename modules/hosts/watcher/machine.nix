{
  self,
  inputs,
  ...
}:
{
  flake.clan.machines.watcher = {
    imports = with self.nixosModules; [
      inputs.disko.nixosModules.disko

      watcher-configuration
      watcher-hardware-configuration
      watcher-disko-config
    ];

    nixpkgs.hostPlatform = "x86_64-linux";
    networking.hostName = "watcher";
  };
}
