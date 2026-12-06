{
  flake.nixosModules.apps-ki =
    {
      pkgs,
      config,
      lib,
      resolvedInputs,
      ...
    }:
    let
      inherit (config.my) username;
      cfg = config.home-manager.users."${username}".programs.ki;

      kiSettingsJson = builtins.toJSON cfg.settings;
    in
    {
      # Set up marker option so other modules know that Ki Editor is enabled
      options.my.markers.ki.enable = lib.mkEnableOption "Ki editor";

      config = {
        # Set marker
        my.markers.ki.enable = true;

        # Make globally available
        environment = {
          systemPackages = [
            resolvedInputs.ki-editor.packages.${pkgs.stdenv.hostPlatform.system}.default
          ];
          variables.EDITOR = lib.mkForce "ki";
        };

        home-manager.users = {
          "${username}" = {
            # Create home-manager option
            options.programs.ki.settings = lib.mkOption {
              type = lib.types.submodule { freeformType = (pkgs.formats.json { }).type; };
              default = { };
            };

            config = {
              # Set home manager options
              programs.ki.settings = {
                custom_keyboard_layouts = {
                  graphite = [
                    [
                      "b"
                      "l"
                      "d"
                      "w"
                      "z"
                      "'"
                      "f"
                      "o"
                      "u"
                      "j"
                    ]
                    [
                      "n"
                      "r"
                      "t"
                      "s"
                      "g"
                      "y"
                      "h"
                      "a"
                      "e"
                      "i"
                    ]
                    [
                      "q"
                      "x"
                      "m"
                      "c"
                      "v"
                      "k"
                      "p"
                      "."
                      "-"
                      "/"
                    ]
                  ];
                };
                keyboard_layout = "graphite";
                languages = { };
                theme = "Tokyo Night";
                wakatime = {
                  enabled = true;
                  cli_path = lib.getExe pkgs.wakatime-cli;
                };
              };

              # Write options to config file
              xdg.configFile."ki/config.json".text = kiSettingsJson;
            };
          };

          # This is a special case, since I use Ki as root and need the keyboard
          # layout to match, normally I don't set home-manager options for root
          "root".xdg.configFile."ki/config.json".text = kiSettingsJson;
        };
      };
    };
}
