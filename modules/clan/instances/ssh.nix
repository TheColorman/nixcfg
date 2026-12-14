{
  # Defines 2 Clan instances for the ssh service, creating 2 disjoint groups of
  # machines that generate and trust ssh keys within the group, but don't trust
  # the keys from the other group.
  flake.clan.inventory.instances =
    let
      mkInstance = suffix: {
        module = {
          name = "ssh";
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
}
