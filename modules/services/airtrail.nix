{
  flake.nixosModules.services-airtrail =
    { config, resolvedInputs, ... }:
    let
      airtrailSecrets = (import "${resolvedInputs.nix-secrets}/evaluation-secrets.nix").services.airtrail;
      authentikSecrets =
        (import "${resolvedInputs.nix-secrets}/evaluation-secrets.nix").services.authentik;

      airtrailDomain = airtrailSecrets.domain;
      authentikDomain = authentikSecrets.domain;
      port = "3323";
    in
    {
      virtualisation.oci-containers.containers = {
        airtrail-db = {
          image = "docker.io/postgres:18.7-alpine3.24@sha256:75dcac3dfb1cd01ca3536910bbc84128759362f8b118bf8c55b38a94f68f3b73";
          environment = {
            POSTGRES_DB = "airtrail";
            POSTGRES_USER = "airtrail";
          };
          volumes = [
            "/var/lib/airtrail/database:/var/lib/postgresql"
          ];
          environmentFiles = [
            config.sops.templates."airtrail-db.env".path
          ];
          networks = [ "airtrail" ];
        };
        airtrail = {
          image = "docker.io/johly/airtrail:v3.14.0@sha256:69ef0a421d6a5f99c06d04ea6b66445a5d1261dd533d6efe3bd8bc3e2dfd018f";
          ports = [ "127.0.0.1:${port}:3000" ];
          environment = {
            ORIGIN = "https://${airtrailDomain}";
            ADDRESS_HEADER = "X-Forwarded-For";
            UPLOAD_LOCATION = "/app/uploads";

            OAUTH_ENABLED = "true";
            OAUTH_ISSUER_URL = "https://${authentikDomain}/application/o/airtrail/";
            OAUTH_AUTO_LOGIN = "true";
            OAUTH_HIDE_PASSWORD_FORM = "true";
            OAUTH_BUTTON_TEXT = "Log in with Authentik";
          };
          volumes = [
            "/var/lib/airtrail/uploads:/app/uploads"
          ];
          environmentFiles = [
            config.sops.templates."airtrail.env".path
          ];
          networks = [ "airtrail" ];
        };
      };

      systemd.tmpfiles.rules = [
        "d /var/lib/airtrail 0750 root root -"
        "d /var/lib/airtrail/database 0750 70 70 -"
        "d /var/lib/airtrail/uploads 0750 root root -"
      ];

      my.cloudflared.tunnels.airtrail.tokenFile =
        config.sops.secrets."services/airtrail/tunnelToken".path;

      sops = {
        secrets = {
          "services/airtrail/tunnelToken" = { };
          "services/airtrail/dbPassword" = { };
          "services/airtrail/oidcClientId" = { };
          "services/airtrail/oidcClientSecret" = { };
        };
        templates = {
          "airtrail.env".content = ''
            DB_URL=postgres://airtrail:${
              config.sops.placeholder."services/airtrail/dbPassword"
            }@airtrail-db:5432/airtrail
            OAUTH_CLIENT_ID=${config.sops.placeholder."services/airtrail/oidcClientId"}
            OAUTH_CLIENT_SECRET=${config.sops.placeholder."services/airtrail/oidcClientSecret"}
          '';
          "airtrail-db.env".content = ''
            POSTGRES_PASSWORD=${config.sops.placeholder."services/airtrail/dbPassword"}
          '';
        };
      };
    };
}
