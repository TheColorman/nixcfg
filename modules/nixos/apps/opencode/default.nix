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
      vars = config.clan.core.vars.generators."opencode";
    in
    {
      options.my.opencode.enableWeb = lib.mkEnableOption "OpenCode WebUI";

      config = {
        clan.core.vars.generators."opencode" = {
          share = true;
          prompts = {
            "web-password".persist = true;
            "gitlab-url".persist = true;
            "mcp-slack-client-id".persist = true;
            "mcp-slack-client-secret".persist = true;
            "mcp-kagi-token".persist = true;
            "mcp-gitlab-token" = {
              persist = true;
              type = "hidden";
            };
          };
          files = {
            "gitlab-url".owner = username;
            "mcp-slack-client-id".owner = username;
            "mcp-slack-client-secret".owner = username;
            "mcp-kagi-token".owner = username;
            "mcp-gitlab-token".owner = username;
            "web-password".owner = username;
          };
          templates = {
            "mcp-gitlab-auth" = {
              owner = username;
              content = ''
                Bearer ${vars.files.mcp-gitlab-token.placeholder}
              '';
            };
            "mcp-kagi-auth" = {
              owner = username;
              content = ''
                Bearer ${vars.files.mcp-kagi-token.placeholder}
              '';
            };
            "web.env" = {
              owner = username;
              content = ''
                OPENCODE_SERVER_PASSWORD=${vars.files.web-password.placeholder}
              '';
            };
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
                  url = "{file:${vars.files.gitlab-url.path}}";
                  oauth = false;
                  headers = {
                    "Authorization" = "{file:${vars.templates."mcp-gitlab-auth".path}}";
                  };
                };

                "Slack" = {
                  type = "remote";
                  url = "https://mcp.slack.com/mcp";
                  oauth = {
                    client_id = "{file:${vars.files.mcp-slack-client-id.path}}";
                    client_secret = "{file:${vars.files.mcp-slack-client-secret.path}}";
                    scope = "search:read.public channels:history channels:read search:read.private groups:history groups:read";
                    callback_port = 19876;
                    redirect_uri = "http://localhost:19876/callback";
                  };
                };

                "Kagi" = {
                  type = "remote";
                  url = "https://mcp.kagi.com/mcp";
                  headers = {
                    "Authorization" = "{file:${vars.templates."mcp-kagi-auth".path}}";
                  };
                };
              };
              plugins = [ "@wakatime/opencode-wakatime" ];
            };
            agents = {
              "manager" = ./agents/manager.md;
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
              environmentFile = vars.templates."web.env".path;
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
