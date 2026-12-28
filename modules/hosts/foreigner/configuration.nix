{
  self,
  inputs,
  ...
}:
{
  flake.nixosModules.foreigner-configuration =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      cfg = config.my;
    in
    {
      imports = with self.nixosModules; [
        inputs.nixos-wsl.nixosModules.default
        common
        apps-btop
        apps-git
        apps-jujutsu
        apps-ki
        apps-neovim
        apps-nix
        apps-opencode
        profiles-language-servers
        services-docker
        services-gpg
        services-sops
        services-tailscale
        services-vscode-server
        system-locale-danish
        utils-emulation
        utils-shell-fish
        utils-tmux
      ];

      my = {
        username = "boarder";
        stateVersion = "24.05";
      };

      wsl = {
        enable = true;
        defaultUser = cfg.username;
        interop.register = true;
      };

      services = {
        # envfs is broken in wsl - makes system unbootable
        envfs.enable = lib.mkForce false;
        gnome.gnome-keyring.enable = true;
      };

      home-manager.users."${cfg.username}".programs.fish.shellAliases = {
        docker = "/run/current-system/sw/bin/docker";
        k = "kubectl";
      };

      environment.systemPackages = [
        pkgs.kmod
      ];

      users.users."${cfg.username}" = {
        isNormalUser = true;
        extraGroups = [
          "wheel"
          "dialout"
        ];
        packages = with pkgs; [
          alejandra
          aria2
          attic-client
          dig
          fastfetch
          fluxcd-operator
          git-cliff
          glab
          kubectl
          kubernetes-helm
          killall
          nixd
          nixfmt
          ripgrep
          wl-clipboard

          inputs.herdr.packages.${pkgs.stdenv.hostPlatform.system}.default
        ];
      };

      security.pki.certificates = [
        (import "${inputs.nix-secrets}/evaluation-secrets.nix").boarding.extraCerts
      ];

      time.timeZone = "Europe/Copenhagen";
    };
}
