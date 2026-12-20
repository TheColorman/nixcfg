{
  # Defines a Clan generator that generates hex passwords. The generator
  # produces the following files for each attribute defined under
  # `passwords.<name>`:
  #  - <name>: file of random hex characters
  flake.modules.generators.password =
    {
      lib,
      options,
      config,
      ...
    }:
    let
      inherit (lib)
        mkOption
        types
        mapAttrs
        mapAttrsToList
        escapeShellArg
        join
        ;
    in
    {
      options.passwords = mkOption {
        description = ''
          Unique passwords to generate. Each attribute will generate a new
          random value.
        '';
        type =
          with types;
          attrsOf (submodule {
            options.length = mkOption {
              description = ''
                The number of bytes in the generated password.
              '';
              type = types.ints.positive;
              default = 32;
            };
          });
      };

      config = {
        validation = config.passwords |> mapAttrs (name: value: "${name}-${toString value.length}");
        files = config.passwords |> mapAttrs (_name: _value: { });

        runtimeInputs = [ config.pkgs.openssl ];

        script =
          config.passwords
          |> mapAttrsToList (
            name: value: ''
              openssl rand \
                -hex ${escapeShellArg value.length} \
                > $out/${escapeShellArg name}
            ''
          )
          |> join "\n";
      };
    };
}
