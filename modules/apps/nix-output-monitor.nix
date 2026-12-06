{
  flake.nixosModules.apps-nix-output-monitor =
    { pkgs, resolvedInputs, ... }:
    {
      environment.systemPackages = [ pkgs.nix-output-monitor ];

      # Use unstable git version of nom
      nixpkgs.overlays = [
        (_final: _prev: {
          nix-output-monitor =
            resolvedInputs.nix-output-monitor.packages.${pkgs.stdenv.hostPlatform.system}.default;
        })
      ];
    };
}
