{ inputs, ... }:
{
  # From numtide/llm-agents.nix rather than nixpkgs, which lags releases by weeks.
  # The repo's skills/ is linked out-of-store so edits apply without a switch.
  den.aspects.agent.claude-code.homeManager =
    { config, pkgs, ... }:
    {
      home.packages = [ inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code ];

      home.file.".claude/skills/nix-managed".source =
        config.lib.file.mkOutOfStoreSymlink "/home/aristide/.config/nixos/skills/";
    };
}
