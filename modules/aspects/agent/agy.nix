{ inputs, ... }:
{
  # The repo's skills/ is linked out-of-store so edits apply without a switch (standalone
  # homes only: it reads `home.flakePath`).
  den.aspects.agent.agy.homeManager =
    {
      config,
      home,
      pkgs,
      ...
    }:
    {
      home.packages = [ inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.antigravity-cli ];

      home.file.".gemini/antigravity-cli/skills/".source =
        config.lib.file.mkOutOfStoreSymlink "${home.flakePath}/skills/";
    };
}
