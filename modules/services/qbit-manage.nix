{
  flake.nixosModules.services-qbit-manage =
    { config, resolvedInputs, ... }:
    let
      qbitSecrets = (import "${resolvedInputs.nix-secrets}/evaluation-secrets.nix").services.qbit_manage;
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
    };
}
