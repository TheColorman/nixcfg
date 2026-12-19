{
  flake.nixosModules.services-playit =
    { config, ... }:
    {
      services.playit = {
        enable = true;
        secretPath = config.sops.secrets."services/playit/secret".path;
      };

      sops.secrets."services/playit/secret" = { };
    };
}
