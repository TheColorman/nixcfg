{ self, ... }: {
  # Defines a Clan service that generates SSH keys for all clients, and trusts
  # them in all servers.
  flake.clan.modules.ssh = { clanLib, ... }: {
    roles.client.perInstance = {
      nixosModule =
        { config, ... }:
        let
          inherit (config.my) username;
          inherit (config.clan.core.vars) generators;
        in
        {
          clan.core.vars.generators.ssh-client-key = {
            imports = [ self.modules.generators.ssh-key ];

            owner = username;
            hostname = config.networking.hostName;
          };

          programs.ssh.extraConfig = ''
            Match localuser ${username}
              IdentityFile ${generators.ssh-client-key.files."key".path}
          '';
        };
    };

    roles.server.perInstance = { roles, ... }: {
      nixosModule =
        { config, ... }:
        let
          inherit (config.my) username;
        in
        {
          services.openssh.enable = true;

          users.users."${username}".openssh.authorizedKeys.keys =
            roles.client.machines
            |> builtins.attrNames
            |> map (
              machine:
              clanLib.getPublicValue {
                flake = config.clan.core.settings.directory;
                inherit machine;
                generator = "ssh-client-key";
                file = "key.pub";
              }
            );
        };
    };
  };

}
