{
  # Defines a Clan generator that generates an OpenSSH keypair. The generator
  # produces the following files:
  #  - key: secret private key file
  #  - key.pub: non-secret public key file
  flake.modules.generators.ssh-key =
    {
      lib,
      options,
      config,
      ...
    }:
    {
      options = {
        owner = lib.mkOption {
          description = ''
            User that owns the keypair, and can read the private key.
          '';
          type = lib.types.str;
          default = "root";
        };

        hostname = lib.mkOption {
          description = ''
            Hostname used in the key comment. If not specified, only the owner
            name will be included. Updating this value will not regenerate the
            key.
          '';
          type = lib.types.nullOr lib.types.str;
          default = null;
        };

        algorithm = lib.mkOption {
          description = "The algorithm used to generate the key.";
          type = lib.types.str; # Not enum so I don't have to keep it up to date
          default = "mldsa44-ed25519";
        };

        package = lib.mkPackageOption config.pkgs "openssh" { };
      };

      config = {
        validation = {
          inherit (config) algorithm;
        };

        share = false;
        files = {
          "key" = {
            inherit (config) owner;
            secret = true;
            mode = "0400";
          };
          "key.pub".secret = false;
        };

        runtimeInputs = [ config.package ];

        script =
          let
            hostname = lib.optionalString (config.hostname != null) "@${config.hostname}";
          in
          ''
            ssh-keygen \
              -t ${config.algorithm} \
              -N "" \
              -C "${config.owner}${hostname}" \
              -f "$out/key"
          '';
      };
    };
}
