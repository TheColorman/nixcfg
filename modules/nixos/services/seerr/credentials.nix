{ self, ... }: {
  flake.nixosModules.services-seerr-credentials =
    { config, ... }:
    let
      vars = config.clan.core.vars.generators."seerr";
    in
    {
      clan.core.vars.generators."seerr" = {
        imports = [ self.modules.generators.password ];

        share = true;

        # Option fnom the password generator
        passwords."api-key" = { };
        prompts."cf_tunnel_token".persist = true;
        templates."seerr.env".content = ''
          API_KEY=${vars.files."api-key".placeholder}
        '';
      };
    };
}
