{
  config,
  pkgs,
  inputs,
  ...
}:
{
  home.packages = [
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode2
  ];

  home.file.".opencode/skills".source =
    config.lib.file.mkOutOfStoreSymlink "/home/aristide/.config/nixos/skills/";
}
