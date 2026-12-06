{ inputs, ... }: {
  den.homes.x86_64-linux."aristide@tartiflex" = { };

  den.aspects."aristide@tartiflex".homeManager = {
    _module.args.inputs = inputs;

    imports = [
      ./_home/home.nix
      ./_home/git.nix
      ./_home/firefox.nix
      ./_home/niri.nix
      ./_home/opencode.nix
    ];
  };
}
