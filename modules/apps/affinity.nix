{
  flake.nixosModules.apps-affinity =
    {
      config,
      pkgs,
      resolvedInputs,
      ...
    }:
    {
      nixpkgs.overlays = [ resolvedInputs.affinity-nix.overlays.default ];

      home-manager.users."${config.my.username}".home.packages = [
        pkgs.affinity-v3
      ];
    };
}
