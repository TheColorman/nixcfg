# Nix config

![hours spent last 30 days](https://waka.colorman.me/api/badge/colorman/interval:30_days/project:nixcfg?label=last%2030d)

[dendritic](https://github.com/mightyiam/dendritic) [clan](https://clan.lol)
system configurations for all my machines

## Layout

- `modules/` - Tree-imported Nix modules.
  - `clan/` - Clan generatons, services and instances.
    - `extensions/` - Custom extensions to the existing Clan modules with custom
      logic.
    - `generators/` - Reusable Clan generators, to be imported into Clan
      services or regular NixOS modules when they don't need to be orchestrated
      across machines.
    - `instances/` - Instances of Clan services applied to machines.
    - `services/` - Custom Clan services, usually accompanied by an instance
      with the same name.
  - `hosts/` - Configuration for each machine, always contains `machine.nix` for
    clan setup and `configuration.nix` for machine-specific config, with
    `hardware-configuration.nix` and `disko-config.nix` present depending on the
    machine.
    - `archer/` - Framework laptop.
    - `caster/` - Media + general purpose server.
    - `foreigner/` - WSL laptop.
    - `lancer/` - Bootable USB drive.
    - `mooncancer` - WSL desktop.
    - `pretender/` - Secondary dashboard PC.
    - `rider/` - Raspberry Pi 4B.
    - `saber/` - Desktop computer.
    - `watcher/` - Huawei laptop server.
  - `nixos/` - Modules that define composable NixOS configuration.
    - `apps/` - Applications I use interactively. Git, neovim, mpv.
    - `profiles/` - Multipe applications/services/modules composed into larger
      profiles. Gaming, language servers.
    - `services/` - Background services with no direct influence tools. Docker,
      tailscale, kanata.
    - `system/` - System settings. Boot, desktop environment, networking.
    - `utils/` - Applications that have a more indirect impact on my workflow,
      but still in the foreground. Shells, mounts, terminals.
    - `common.nix` - Common NixOS module imported by all hosts, with global
      configuration.
  - `clan.nix` - Clan definition.
  - `devshell.nix` - Devshell definition.
  - `systems.nix` - The systems Flake Parts configures the flake for.
- `sops/` - Sops data, including host and user keys, group definitions and
  secrets. Automatically managed by Clan.
- `vars/` - Persistent variables used across hosts. Automatically managed by
  clan.
