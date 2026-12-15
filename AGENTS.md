# AGENTS.md

## Structure

- `flake.nix` tree-imports `modules/` as flake-parts modules. These are not automatically enabled NixOS modules: `modules/nixos/` typically exports `flake.nixosModules.<name>`, and hosts or profiles explicitly import them.
- Follow existing exported names, e.g. `modules/nixos/apps/git.nix` exports `apps-git`, and `modules/hosts/archer/configuration.nix` exports `archer-configuration`. Files under `_` directories are helpers/assets, not tree-imported modules.
- `modules/hosts/<host>/machine.nix` registers a Clan machine and imports its configuration and hardware/disko modules; `configuration.nix` selects its NixOS modules. `modules/clan/instances/` applies Clan services by inventory tags; inspect tags before changing shared behavior.
- `modules/nixos/common.nix` defines `my.username` (default `color`) and required `my.stateVersion`. Use `config.my.username` rather than hardcoding a user; foreigner uses `boarder`.
- Clan manages repository data in `sops/` and `vars/`. Lancer and watcher use disko; avoid changing disk layouts casually.

## Verification

- `nix develop` provides the Clan CLI (`.envrc` also uses the flake).
- Focused evaluation: `nix eval .#nixosConfigurations.<host>.config.system.stateVersion --raw`. Build a host with `nix build .#nixosConfigurations.<host>.config.system.build.toplevel`.
- Flake evaluation may require SSH access to the private `nix-secrets` input; foreigner additionally imports its `evaluation-secrets.nix` during evaluation. Never commit plaintext secrets.
- Format Nix with `nixfmt`; `.editorconfig` specifies two-space indentation. The GitHub workflow updates public flake inputs but does not test configurations.

## Operational gotchas

- `foreigner` and `mooncancer` are WSL hosts: keep `services.envfs.enable` force-disabled; the host configs warn it makes WSL unbootable. Their `wsl` inventory tag also applies shared networking settings.
- `services-sops` uses `nix-secrets/secrets.yaml` and host age/SSH keys; this is separate from Clan-managed `sops/` data.
- This is a deployment repository: do not deploy or change live systems without explicit approval. The deploy-rs wrapper in `modules/nixos/apps/deploy-rs.nix` only supplies a CLI; do not assume it defines deployment targets.
