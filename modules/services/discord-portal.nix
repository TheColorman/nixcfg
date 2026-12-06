{
  flake.nixosModules.services-discord-portal =
    { config, resolvedInputs, ... }:
    {
      imports = [
        resolvedInputs.discord-portal.nixosModules.default
      ];

      services.discord-portal.instances.main = {
        enable = true;
        tokenFile = config.sops.secrets.portal_token.path;
      };

      sops.secrets.portal_token = {
        reloadUnits = [ "discord-portal-main.service" ];
        path = "/var/lib/discord-portal-main/token";
      };
    };
}
