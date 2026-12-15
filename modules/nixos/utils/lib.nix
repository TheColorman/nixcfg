{
  flake.nixosModules.utils-lib =
    { lib, config, ... }:
    let
      mkFunc =
        func:
        lib.mkOption {
          readOnly = true;
          default = func;
          type = lib.types.raw;
        };
    in
    {
      options.my.lib = {
        # Takes a Clan variable and converts it into a sops-nix placeholder
        varPlaceholder = mkFunc (
          var:
          let
            prefix = "/run/secrets/";
            name = lib.removePrefix prefix var.path;
          in
          assert lib.hasPrefix prefix var.path;
          assert builtins.hasAttr name config.sops.secrets;
          config.sops.placeholder.${name}
        );
      };
    };
}
