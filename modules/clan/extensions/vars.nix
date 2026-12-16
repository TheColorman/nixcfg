{
  # This NixOS module extends Clan's Vars system, by allowing generators to have
  # templates. Any file referenced in the template must be imported by the
  # target machine that needs the template.
  flake.nixosModules.clan-vars-templates =
    { config, lib, ... }:
    let
      nixosConfig = config;

      inherit (lib) mkOption types;

      templateId = generator: file: "clan/${generator}/${file}";
    in
    {
      options.clan.core.vars.generators = mkOption {
        type = types.attrsOf (
          types.submoduleWith {
            modules = [
              (
                { name, ... }:
                let
                  generatorName = name;
                in
                {
                  options.templates = mkOption {
                    default = { };

                    type = types.attrsOf (
                      types.submodule (
                        { name, ... }:
                        {
                          options = {
                            content = mkOption {
                              type = types.lines;
                            };

                            owner = mkOption {
                              type = types.str;
                              default = "root";
                            };

                            mode = mkOption {
                              type = types.str;
                              default = "0400";
                            };

                            path = mkOption {
                              type = types.str;
                              readOnly = true;
                              default = nixosConfig.sops.templates.${templateId generatorName name}.path;
                            };
                          };
                        }
                      )
                    );
                  };
                }
              )
            ];
          }
        );
      };

      config = {
        clan.core.vars.settings.fileModule =
          { config, ... }:
          {
            options.placeholder = mkOption {
              type = types.str;
              readOnly = true;

              default =
                let
                  prefix = "/run/secrets/";
                  name = lib.removePrefix prefix config.path;
                in
                assert config.secret;
                assert lib.hasPrefix prefix config.path;
                nixosConfig.sops.placeholder.${name};
            };
          };

        sops.templates = lib.mkMerge (
          lib.mapAttrsToList (
            generatorName: generator:
            lib.mapAttrs' (
              name: template:
              lib.nameValuePair (templateId generatorName name) {
                inherit (template) content owner mode;
              }
            ) generator.templates
          ) config.clan.core.vars.generators
        );
      };
    };
}
