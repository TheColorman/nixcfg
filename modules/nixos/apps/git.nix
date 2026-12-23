{
  flake.nixosModules.apps-git =
    {
      config,
      pkgs,
      ...
    }:
    let
      inherit (config.my) username;
    in
    {
      environment.systemPackages = with pkgs; [
        git
        git-credential-manager
      ];

      home-manager.users."${username}".programs = {
        git = {
          enable = true;
          settings = {
            aliases = {
              a = "add";
              c = "commit";
              co = "checkout";
              s = "switch";
              st = "status";
              unda = "reset --soft HEAD~1";
              lg1 = "log --graph --abbrev-commit --decorate --format=format:'%C(bold blue)%h%C(reset) - %C(bold green)(%ar)%C(reset) %s%C(reset) %C(dim white)- %an%C(reset)%C(auto)%d%C(reset)' --all";
              lg2 = "log --graph --abbrev-commit --decorate --format=format:'%C(bold blue)%h%C(reset) - %C(bold cyan)%aD%C(reset) %C(bold green)(%ar)%C(reset)%C(auto)%d%C(reset)%n''          %s%C(reset) %C(dim white)- %an%C(reset)'";
              lg = "lg1";
              aa = "!git add -A && git status";
            };
            branch.sort = "-committerdate";
            column.ui = "auto";
            commit.verbose = true;
            core.excludesfile = "~/.gitignore";
            credential = {
              helper = "manager";
              credentialStore = "secretservice";
            };
            diff = {
              algorithm = "histogram";
              colorMoved = "plain";
              mnemonicPrefix = true;
              renames = true;
            };
            fetch = {
              prune = true;
              pruneTags = true;
              all = true;
            };
            help.autocorrect = "prompt";
            init.defaultBranch = "main";
            merge.conflictstyle = "zdiff3";
            pull.rebase = true;
            push = {
              default = "simple";
              autoSetupRemote = true;
              followTags = true;
            };
            rebase = {
              autoSquash = true;
              autoStash = true;
              updateRefs = true;
              fsmonitor = true;
            };
            rerere = {
              enabled = true;
              autoupdate = true;
            };
            tag.sort = "version:refname";
            user = {
              email = "foss@colorman.me";
              name = "Colorman";
            };
          };
          signing.format = "openpgp";
        };
        gh = {
          enable = true;
          settings.git_protocol = "ssh";
        };
      };
    };
}
