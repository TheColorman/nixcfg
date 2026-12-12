{ inputs, ... }: {
  flake.nixosModules.apps-metrolist = { pkgs, config, ... }: {
    nixpkgs.overlays = [
      (_final: prev: {
        nixos-diff = inputs.nixos-diff.packages.${prev.stdenv.hostPlatform.system}.default;
      })
    ];

    home-manager.users."${config.my.username}".home.packages = [
      pkgs.nixos-diff
    ];
  };
}
