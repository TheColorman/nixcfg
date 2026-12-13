{
  flake.clan = {
    # The ssh key generator module
    modules.ssh-keys = { clanLib, ... }: {
      roles.client.perInstance = {
        nixosModule =
          {
            config,
            pkgs,
            lib,
            ...
          }:
          let
            inherit (config.my) username;
            inherit (config.clan.core.vars) generators;
          in
          {
            clan.core.vars.generators.ssh-client-key = {
              share = false;
              files = {
                "id_mldsa44_ed25519" = {
                  secret = true;
                  group = config.users.users."${username}".group;
                  mode = "0400";
                  owner = username;
                };
                "id_mldsa44_ed25519.pub".secret = false;
              };

              runtimeInputs = [ pkgs.openssh ];

              script = ''
                ssh-keygen \
                  -t mldsa44-ed25519 \
                  -N "" \
                  -C "${username}@${config.networking.hostName}" \
                  -f "$out/id_mldsa44_ed25519"
              '';
            };

            programs.ssh.extraConfig = ''
              Match localuser ${username}
                IdentityFile ${generators.ssh-client-key.files."id_mldsa44_ed25519".path}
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
                  file = "id_mldsa44_ed25519.pub";
                }
              );
          };
      };
    };
    inventory.instances =
      let
        mkInstance = suffix: {
          module = {
            name = "ssh-keys";
            input = "self";
          };
          roles = {
            server.tags = [ "server${suffix}" ];
            client.tags = [ "client${suffix}" ];
          };
        };
      in
      {
        # Module instances running on machines
        ssh-keys-int = mkInstance "-int";
        ssh-keys-ext = mkInstance "-ext";
      };
  };
}
