{
  flake.nixosModules.services-sops =
    {
      config,
      pkgs,
      resolvedInputs,
      ...
    }:
    let
      inherit (builtins) toString;
      inherit (config.my) username;
    in
    {
      imports = [ resolvedInputs.sops-nix.nixosModules.sops ];

      environment.systemPackages = [ pkgs.age ];

      sops = {
        defaultSopsFile = "${toString resolvedInputs.nix-secrets}/secrets.yaml";
        age = {
          sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
          keyFile = "/var/lib/sops-nix/key.txt";
          generateKey = true;
        };
        secrets = {
          color_passwd = {
            neededForUsers = true;
          };
          tailscale_auth = { };
          lastfm_api_key = {
            owner = config.users.users."${username}".name;
          };
          anki_passwd_plaintext = { };
        };
      };
    };
}
