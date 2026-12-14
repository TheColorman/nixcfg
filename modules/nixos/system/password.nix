{
  flake.nixosModules.system-password =
    { config, pkgs, ... }:
    let
      inherit (config.my) username;
    in
    {
      clan.core.vars.generators."user-password" = {
        share = true;

        prompts.password = {
          description = "User password";
          type = "hidden";
        };

        files.hash = {
          secret = true;
          neededFor = "users";
        };

        runtimeInputs = [ pkgs.mkpasswd ];

        script = ''
          mkpasswd --method=yescrypt --stdin \
            < "$prompts/password" \
            | tr -d '\n' > "$out/hash"
        '';
      };

      users = {
        mutableUsers = false;
        users."${username}".hashedPasswordFile =
          config.clan.core.vars.generators."user-password".files.hash.path;
      };
    };
}
