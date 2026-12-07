{ inputs, ... }:
{
  # From numtide/llm-agents.nix rather than nixpkgs, which lags releases by weeks.
  # The repo's skills/ is linked out-of-store so edits apply without a switch (standalone
  # homes only: it reads `home.flakePath`).
  den.aspects.agent.claude-code.homeManager =
    {
      config,
      home,
      pkgs,
      ...
    }:
    {
      home.packages = [ inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code ];

      home.file.".claude/skills/nix-managed".source =
        config.lib.file.mkOutOfStoreSymlink "${home.flakePath}/skills/";
    };
}
