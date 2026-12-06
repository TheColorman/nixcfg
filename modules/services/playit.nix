{
  flake.nixosModules.services-playit =
    { config, resolvedInputs, ... }:
    {
      imports = [ resolvedInputs.playit-nixos-module.nixosModules.default ];

      services.playit = {
        enable = true;
        secretPath = config.sops.secrets."services/playit/secret".path;
      };

      sops.secrets."services/playit/secret" = { };
    };
}
