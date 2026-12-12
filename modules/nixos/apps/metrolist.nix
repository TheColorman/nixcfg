{ inputs, ... }: {
  flake.nixosModules.apps-metrolist = { pkgs, config, ... }: {
    nixpkgs.overlays = [
      (_final: prev: {
        metrolist = inputs.metrolist.packages.${prev.stdenv.hostPlatform.system}.default;
      })
    ];

    home-manager.users."${config.my.username}".home.packages = [
      pkgs.metrolist
    ];
  };
}
