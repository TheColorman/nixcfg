{ inputs, ... }: {
  flake.nixosModules.apps-opencode =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      inherit (config.my) username;
      myLib = config.my.lib;

      vars = config.clan.core.vars.generators."opencode".files;
      inherit (config.sops) templates;
    in
    {
      options.my.opencode.enableWeb = lib.mkEnableOption "OpenCode WebUI";

      config = {
        clan.core.vars.generators."opencode" = {
          share = true;
          prompts = {
            web-password.persist = true;
            gitlab-url.persist = true;
            mcp-slack-client-id.persist = true;
            mcp-slack-client-secret.persist = true;
            mcp-kagi-auth.persist = true;
          };
          files = {
            gitlab-url.owner = username;
            mcp-slack-client-id.owner = username;
            mcp-slack-client-secret.owner = username;
            mcp-kagi-auth.owner = username;
            web-password.owner = username;
          };
        };

        sops.templates = {
          "opencode-mcp-kagi-auth" = {
            owner = username;
            content = ''
              Bearer ${myLib.varPlaceholder vars.mcp-kagi-auth}
            '';
          };
          "opencode-web.env" = {
            owner = username;
            content = ''
              OPENCODE_SERVER_PASSWORD=${myLib.varPlaceholder vars.web-password}
            '';
          };
        };

        home-manager.users."${username}".programs.opencode = lib.mkMerge [
          {
            enable = true;
            context = ./context.md;
            settings = {
              mcp.servers = {
                "GitLab" = {
                  type = "remote";
                  url = "{file:${vars.gitlab-url.path}}";
                };

                "Slack" = {
                  type = "remote";
                  url = "https://mcp.slack.com/mcp";
                  oauth = {
                    client_id = "{file:${vars.mcp-slack-client-id.path}}";
                    client_secret = "{file:${vars.mcp-slack-client-secret.path}}";
                    scope = "search:read.public channels:history channels:read search:read.private groups:history groups:read";
                    callback_port = 19876;
                    redirect_uri = "http://localhost:19876/callback";
                  };
                };

                "Kagi" = {
                  type = "remote";
                  url = "https://mcp.kagi.com/mcp";
                  headers = {
                    "Authorization" = "{file:${templates."opencode-mcp-kagi-auth".path}}";
                  };
                };
              };
              plugins = [ "@wakatime/opencode-wakatime" ];
            };
            commands = {
              "rebase" = ./commands/rebase.md;
              "reviewed" = ./commands/reviewed.md;
            };
            skills =
              let
                mkSkillSet =
                  dir:
                  let
                    skillDir = "${dir}/skills/";
                  in
                  builtins.readDir skillDir
                  |> lib.filterAttrs (_: type: type == "directory")
                  |> lib.mapAttrs (name: _: "${skillDir}/${name}");
                mkSkills = repos: repos |> map mkSkillSet |> builtins.foldl' (acc: attrs: acc // attrs) { };
              in
              mkSkills (
                with inputs;
                [
                  skill-last30days
                  skill-seo
                  skill-security-audit
                ]
              );
          }
          (lib.mkIf config.my.opencode.enableWeb {
            web = {
              enable = true;
              environmentFile = templates."opencode-web.env".path;
              extraArgs = [
                "--hostname"
                "0.0.0.0"
              ];
            };
          })
        ];
      };
    };
}
