{ inputs, ... }:
{
  flake.nixosModules.services-qbit-manage =
    { config, ... }:
    let
      qbitSecrets = (import "${inputs.nix-secrets}/evaluation-secrets.nix").services.qbit_manage;
      domain = "manage.torrent.color";
      crtCfg = config.my.certificates.certs."${domain}";
      cfg = config.services.qbit-manage;
    in
    {
      services = {
        qbit-manage = {
          enable = true;
          commands = {
            recheck = true;
            tagUpdate = true;
            tagTrackerError = true;
            tagNoHardLinks = true;
          };
          settings = {
            qbt = {
              host = "https://torrent.color";
              user = "!ENV QBT_USER";
              pass = "!ENV QBT_PASS";
            };
            directory = {
              root_dir = "/mnt/neodata/default/Vault/Torrents/.data";
              recycle_bin = "/mnt/neodata/default/Vault/Torrents/.data/.RecycleBin";
              orphaned_dir = "/mnt/neodata/default/Vault/Torrents/.data/orphaned_data";
            };
            cat = qbitSecrets.categories;
            tracker = qbitSecrets.trackers;
            nohardlinks = qbitSecrets.nohardlinks;
          };
          environmentFile = config.sops.templates."qbit_manage.env".path;
          webServer = {
            enable = true;
            host = "127.0.0.1";
          };
        };

        nginx.virtualHosts."${domain}" = {
          locations."/".proxyPass = "http://${cfg.webServer.host}:${toString cfg.webServer.port}";
          forceSSL = true;

          sslCertificateKey = crtCfg.key.path;
          sslCertificate = crtCfg.crt.path;
        };
      };

      sops = {
        secrets = {
          "services/qbittorrentvpn/webuiUser" = { };
          "services/qbittorrentvpn/webuiPass" = { };
        };

        templates."qbit_manage.env".content = ''
          QBT_USER=${config.sops.placeholder."services/qbittorrentvpn/webuiUser"}
          QBT_PASS=${config.sops.placeholder."services/qbittorrentvpn/webuiPass"}
        '';
      };

      my.certificates.certs."${domain}" = { };
    };
}
