{ inputs, ... }:
{
  den.aspects.agent.opencode.homeManager =
    {
      config,
      home,
      pkgs,
      ...
    }:
    {
      # Through programs.opencode so other aspects can add settings and skills: it writes only
      # opencode.json (and only when settings are set), leaving the app-owned opencode.jsonc
      # and cli.json alone. OpenCode merges both files.
      programs.opencode = {
        enable = true;
        package = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode2;
      };

      home.file.".opencode/skills".source =
        config.lib.file.mkOutOfStoreSymlink "${home.flakePath}/skills/";
    };
}
