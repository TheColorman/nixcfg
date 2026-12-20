{ self, ... }: {
  flake.nixosModules.services-seerr =
    { config, ... }:
    let
      domain = "jellyseerr.color";

      cfg = config.services.seerr;
      crtCfg = config.my.certificates.certs."${domain}";
      vars = config.clan.core.vars.generators."seerr";
    in
    {
      imports = [ self.nixosModules.services-seerr-credentials ];

      services = {
        seerr = {
          enable = true;
          openFirewall = true;
        };

        nginx.virtualHosts."${domain}" = {
          locations."/".proxyPass = "http://127.0.0.1:${toString cfg.port}";
          forceSSL = true;

          sslCertificateKey = crtCfg.key.path;
          sslCertificate = crtCfg.crt.path;
        };
      };

      my = {
        certificates.certs."${domain}" = { };
        cloudflared.tunnels.jellyseerr.tokenFile = vars.files."cf_tunnel_token".path;
      };

      systemd.services."seerr".serviceConfig.EnvironmentFile = [ vars.templates."seerr.env".path ];
    };
}
