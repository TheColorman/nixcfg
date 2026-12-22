{
  flake.nixosModules.services-jellyfin-credentials = { pkgs, ... }: {
    clan.core.vars.generators."jellyfin" = {
      share = true;

      files."server-id".secret = false;

      script = ''
        printf '%s' 'a32d697e0563415b86ea3e5c987bc333' > "$out/server-id"
      '';
    };
  };
}
