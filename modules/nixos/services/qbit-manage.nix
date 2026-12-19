{ inputs, ... }:
{
  flake.nixosModules.services-qbit-manage =
    { config, ... }:
    let
      qbitSecrets = (import "${inputs.nix-secrets}/evaluation-secrets.nix").services.qbit_manage;
      domain = "manage.torrent.color";
      crtCfg = config.my.certificates.certs."${domain}";
      cfg = config.services.qbit-manage;
      vars = config.clan.core.vars.generators."qbit-manage";
    in
    {
      clan.core.vars.generators."qbit-manage" = {
        prompts = {
          "web-user".persist = true;
          "web-pass".persist = true;
          "qbt-user".persist = true;
          "qbt-pass".persist = true;
        };
        templates."qbit-manage.env" = {
          content = ''
            QBT_WEB_USERNAME=${vars.files."web-user".placeholder}
            QBT_WEB_PASSWORD=${vars.files."web-pass".placeholder}
            QBT_WEB_PASSWORD_RESET=true
            QBT_USER=${vars.files."qbt-user".placeholder}
            QBT_PASS=${vars.files."qbt-pass".placeholder}
          '';
        };
      };

      services = {
        qbit-manage = {
          enable = true;
          commands = {
            schedule = 24 * 60;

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
          environmentFile = vars.templates."qbit-manage.env".path;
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

      # Give qbit-manage access to the torrents folder
      systemd.tmpfiles.rules = [
        "a+ / - - - - u:qbit-manage:--x"
        "a+ /mnt - - - - u:qbit-manage:--x"
        "a+ /mnt/neodata - - - - u:qbit-manage:--x"
        "a+ /mnt/neodata/default - - - - u:qbit-manage:--x"
        "a+ /mnt/neodata/default/Vault - - - - u:qbit-manage:--x"
        "a+ /mnt/neodata/default/Vault/Torrents - - - - u:qbit-manage:--x"
        "a+ /mnt/neodata/default/Vault/Torrents/.data - - - - u:qbit-manage:rwX,d:u:qbit-manage:rwx"
      ];

      my.certificates.certs."${domain}" = { };
    };
}
