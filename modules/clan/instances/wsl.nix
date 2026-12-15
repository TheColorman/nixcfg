{
  # Defines an instance of the importer Clan service that apply shared
  # configuration to all WSL hosts.
  flake.clan.inventory.instances.wsl = {
    module.name = "importer";

    roles.default = {
      tags = [ "wsl" ];
      extraModules = [
        {
          # Let Windows manage WSL networking
          networking.useNetworkd = false;
        }
      ];
    };
  };
}
