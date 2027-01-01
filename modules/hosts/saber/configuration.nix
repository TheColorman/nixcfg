{ self, inputs, ... }:
{
  flake.nixosModules.saber-configuration =
    {
      config,
      pkgs,
      ...
    }:
    let
      cfg = config.my;
    in
    {
      imports = with self.nixosModules; [
        common
        apps-btop
        apps-deploy-rs
        apps-evince
        apps-feh
        apps-git
        apps-hashcat
        apps-jftui
        apps-jujutsu
        apps-ki
        apps-kitty
        apps-lutris
        apps-mpv
        apps-neovim
        apps-nix
        apps-opencode
        apps-pano-scrobbler
        apps-photocraft
        apps-vesktop
        apps-virt-manager
        apps-vscode
        apps-waydroid
        apps-zen-browser
        profiles-gaming
        profiles-hacking
        profiles-language-servers
        services-caelestia
        services-docker
        services-gnome-keyring
        services-gpg
        services-kanata
        services-kdeconnect
        services-safeeyes
        services-sops
        services-syncthing
        services-tailscale
        services-yubikey
        system-audio
        system-bluetooth
        system-boot
        system-boot-bootvine
        system-certs
        system-desktop-hyprland
        system-display
        system-locale-danish
        system-networking
        utils-emulation
        utils-shell-fish
        utils-stylix
      ];

      my = {
        username = "color";
        stateVersion = "24.05";
        opencode.enableWeb = true;
      };

      environment.etc.hosts.mode = "0644"; # Make hosts file writable
      users.users."${cfg.username}" = {
        isNormalUser = true;
        description = "color";
        extraGroups = [
          "networkmanager"
          "wheel"
        ];
        packages = with pkgs; [
          aria2
          cachix
          chromium
          dig
          fastfetch
          jq
          killall
          lmstudio
          nixpkgs-fmt
          nixpkgs-review
          obsidian
          p7zip
          pear-desktop
          prismlauncher
          ripgrep
          signal-desktop
          speed-cloudflare-cli
          telegram-desktop
          unzip
          wireguard-tools

          inputs.herdr.packages.${pkgs.stdenv.hostPlatform.system}.default
        ];
      };

      services = {
        openssh.enable = true;
        fwupd.enable = true;
        # Disable shutdown on power button press
        logind.settings.Login.HandlePowerKey = "ignore";
        kmscon.enable = true;
      };

      time.timeZone = "Europe/Copenhagen";

      hardware = {
        opentabletdriver.enable = true;
        uinput.enable = true;
      };

      boot.kernelModules = [ "uinput" ];

      home-manager.users."${cfg.username}" = {
        # btop rocm for AMD GPU
        programs.btop.package = pkgs.btop-rocm;

        wayland.windowManager.hyprland.settings.monitor = [
          {
            output = "desc:ASUSTek COMPUTER INC VG27AQM1A T1LMQS047984";
            mode = "2560x1440@240";
            position = "0x0";
            scale = "auto";
            bitdepth = 10;
            # controls the VRR (Adaptive Sync) of your monitors. 0 - off, 1 - on,
            # 2 - fullscreen only, 3 - fullscreen with video or game content type
            vrr = 3;
            supports_wide_color = 1;
            supports_hdr = 1;
            sdr_min_luminance = 0.005;
            sdr_max_luminance = 200;
            min_luminance = 0.5;
            max_luminance = 400;
            max_avg_luminance = 350;
          }
          {
            output = "desc:ASUSTek COMPUTER INC VG27AQM1A T1LMQS047972";
            mode = "2560x1440@240";
            position = "2560x0";
            scale = "auto";
            bitdepth = 10;
            # controls the VRR (Adaptive Sync) of your monitors. 0 - off, 1 - on,
            # 2 - fullscreen only, 3 - fullscreen with video or game content type
            vrr = 3;
            supports_wide_color = 1;
            supports_hdr = 1;
            sdr_min_luminance = 0.005;
            sdr_max_luminance = 200;
            min_luminance = 0.5;
            max_luminance = 400;
            max_avg_luminance = 350;
          }
        ];
      };
    };
}
