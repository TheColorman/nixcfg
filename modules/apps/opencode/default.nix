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
    in
    {
      options.my.opencode.enableWeb = lib.mkEnableOption "OpenCode WebUI";

      config = {
        home-manager.users."${username}".programs.opencode = lib.mkMerge [
          {
            enable = true;
            context = ./context.md;
            settings = {
              mcp.servers = {
                "GitLab" = {
                  type = "remote";
                  url = "{file:${config.sops.secrets."oc/mcp/gitlab/url".path}}";
                };

                "Slack" = {
                  type = "remote";
                  url = "https://mcp.slack.com/mcp";
                  oauth = {
                    client_id = "{file:${config.sops.secrets."oc/mcp/slack/clientId".path}}";
                    client_secret = "{file:${config.sops.secrets."oc/mcp/slack/clientSecret".path}}";
                    scope = "search:read.public channels:history channels:read search:read.private groups:history groups:read";
                    callback_port = 19876;
                    redirect_uri = "http://localhost:19876/callback";
                  };
                };

                "Kagi" = {
                  type = "remote";
                  url = "https://mcp.kagi.com/mcp";
                  headers = {
                    "Authorization" = "{file:${config.sops.templates."oc-mcp-kagi-auth".path}}";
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
              environmentFile = config.sops.templates."opencode-web.env".path;
              extraArgs = [
                "--hostname"
                "0.0.0.0"
              ];
            };
          })
        ];

        sops = {
          secrets = {
            "oc/mcp/gitlab/url".owner = username;
            "oc/mcp/slack/clientId".owner = username;
            "oc/mcp/slack/clientSecret".owner = username;
            "oc/mcp/kagi/bearerToken".owner = username;
            "services/opencode/password".owner = username;
          };
          templates = {
            "oc-mcp-kagi-auth" = {
              owner = username;
              content = ''
                Bearer ${config.sops.placeholder."oc/mcp/kagi/bearerToken"}
              '';
            };
            "opencode-web.env" = {
              owner = username;
              content = ''
                OPENCODE_SERVER_PASSWORD=${config.sops.placeholder."services/opencode/password"}
              '';
            };
          };
        };
      };
    };
}
