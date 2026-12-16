{ self, ... }: {
  flake.clan.inventory.instances.clan-core-extensions = {
    module.name = "importer";

    roles.default = {
      tags = [ "all" ];

      extraModules = [
        self.nixosModules.clan-vars-templates
      ];
    };
  };
}
