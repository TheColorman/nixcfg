{
  flake.nixosModules.apps-photocraft =
    {
      pkgs,
      config,
      resolvedInputs,
      ...
    }:
    let
      inherit (config.my) username;
    in
    {
      nixpkgs.overlays = [ resolvedInputs.photocraft.overlays.default ];

      home-manager.users."${username}".home.packages = [
        pkgs.photocraft
      ];
    };
}
