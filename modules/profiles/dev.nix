{ den, ... }:
{
  # Command-line dev environment: every host and home `aristide` exists on.
  den.aspects.profiles.dev.includes = with den.aspects; [
    editor.nvim
    dev.git
    dev.lazygit
    dev.direnv
    dev.infra
    dev.gh
    lang.c
    lang.go
    lang.json
    lang.nix
    lang.python
    lang.rust
    lang.shell
    lang.yaml
    agent.claude-code
    agent.opencode
    agent.agy
  ];
}
