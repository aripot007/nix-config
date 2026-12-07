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
      home.packages = [ inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode2 ];

      home.file.".opencode/skills".source =
        config.lib.file.mkOutOfStoreSymlink "${home.flakePath}/skills/";
    };
}
