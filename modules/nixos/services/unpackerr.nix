{
  flake.nixosModules.services-unpackerr =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      unpackerrUser = config.services.unpackerr.user;

      sonarrKey = config.sops.secrets."services/sonarr/apiKey".path;
      radarrKey = config.sops.secrets."services/radarr/apiKey".path;
    in
    {
      services.unpackerr = {
        enable = true;
        settings = {
          error_stderr = true;

          sonarr = [
            {
              url = "https://sonarr.color";
              api_key = "filepath:${sonarrKey}";
              paths = [ "/mnt/neodata/default/Vault/Torrents/.data/sonarr" ];
            }
          ];
          radarr = [
            {
              url = "https://radarr.color";
              api_key = "filepath:${radarrKey}";
              paths = [ "/mnt/neodata/default/Vault/Torrents/.data/radarr" ];
            }
          ];
        };
      };

      systemd.tmpfiles.rules = [
        "a+ /mnt/neodata/default/Vault/Torrents/.data - - - - u:${unpackerrUser}:rwX,d:u:${unpackerrUser}:rwx"
      ];

      sops.secrets = {
        "services/sonarr/apiKey".owner = unpackerrUser;
        "services/radarr/apiKey".owner = unpackerrUser;
      };
    };
}
