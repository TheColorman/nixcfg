{ inputs, ... }: {
  perSystem = { pkgs, system, ... }: {
    devShells.default = pkgs.mkShellNoCC {
      packages = [ inputs.clan-core.packages.${system}.clan-cli ];
    };
  };
}
