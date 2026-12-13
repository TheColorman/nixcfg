{ inputs, ... }: {
  imports = [ inputs.clan-core.flakeModules.default ];

  clan = {
    meta = {
      name = "servants";
      domain = "taild2c7d.ts.net";
    };
  };
}
