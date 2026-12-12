{
  description = "Colorman NixOS configuration flake";

  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);

  inputs = {
    # == Primary modules ==
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";

    # Nix-based configuration framework
    clan-core = {
      url = "git+https://git.clan.lol/clan/clan-core.git?ref=main";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
        disko.follows = "disko";
        sops-nix.follows = "sops-nix";
      };
    };

    # == Add-ons ==
    stylix = {
      # Theming
      url = "github:nix-community/stylix/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Secrets
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-secrets = {
      url = "git+ssh://git@github.com/TheColorman/nix-secrets?shallow=1";
      flake = false;
    };
    # WSL
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # == Packages provided as flakes ==
    # Binary debugger
    pwndbg = {
      url = "github:pwndbg/pwndbg/dev";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Nix User Repo
    nur = {
      url = "github:nix-community/NUR";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };

    # discord bot
    factbot = {
      url = "github:TheColorman/factbot";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # other discord bot
    discord-portal = {
      url = "github:TheColorman/discord-portal";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # disko
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Desktop shell dots
    caelestia-cli = {
      url = "github:caelestia-dots/cli";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        caelestia-shell.follows = "";
      };
    };
    caelestia = {
      url = "github:caelestia-dots/shell";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        caelestia-cli.follows = "caelestia-cli";
      };
    };

    # Zen browser
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Nix-index with prebuilt databases
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Fish jj plugin
    fish-plugin-jj = {
      url = "github:TheColorman/fish-plugin-jj";
      flake = false;
    };

    # Deployment tooling
    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Port exposer for games
    playit-nixos-module = {
      url = "github:pedorich-n/playit-nixos-module";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Grab unstable git version of nom
    nix-output-monitor = {
      url = "github:maralorn/nix-output-monitor";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # ZFS dashbaord - not following nixpkgs due to dependency issues
    zfdash-nix-flake.url = "github:TheColorman/zfdash-nix-flake";

    # Authentik packaged as a NixOS module instead of a Docker image
    authentik-nix.url = "github:nix-community/authentik-nix";

    # Free Photoshop-like program by Canva
    affinity-nix = {
      url = "github:mrshmllow/affinity-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Anchorr arr discord bot
    anchorr = {
      url = "github:TheColorman/anchorr-nix-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };

    # Combinatoric text editor
    ki-editor.url = "github:TheColorman/ki-editor"; # Fork with WakaTime support

    # Seadex downloader
    seadexarr = {
      url = "github:TheColorman/seadexarr-nix-flake/unstable";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };

    # Music scrobbler to e.g. Last.fm
    pano-scrobbler = {
      url = "github:kawaiiDango/pano-scrobbler-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # LLM Agent orchestration
    herdr = {
      url = "github:herdrdev/herdr";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Photoshop alternative
    photocraft = {
      url = "github:nolight132/photocraft-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # IP ffmpeg offloading
    ffmpeg-over-ip = {
      url = "github:TheColorman/ffmpeg-over-ip-nix-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Music player
    metrolist = {
      url = "github:MetrolistGroup/Metrolist";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # NixOS system differ (dix + release changelog diffs)
    nixos-diff = {
      url = "github:TheColorman/nixos-diff";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };

    # Agent skills
    skill-last30days = {
      url = "github:mvanhorn/last30days-skill";
      flake = false;
    };
    skill-seo = {
      url = "github:AgriciDaniel/claude-seo";
      flake = false;
    };
    skill-security-audit = {
      url = "github:cloudflare/security-audit-skill";
      flake = false;
    };
  };
}
