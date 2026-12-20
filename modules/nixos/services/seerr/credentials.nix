{
  flake.nixosModules.services-seerr-credentials =
    { config, ... }:
    {
      clan.core.vars.generators."seerr" = {

        share = true;
        prompts."cf_tunnel_token".persist = true;
      };
    };
}
