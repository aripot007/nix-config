{ den, ... }:
{
  # Command-line dev environment: every host and home `aristide` exists on.
  den.aspects.profiles.dev.includes = with den.aspects; [
    editor.nvim
    dev.git
    dev.lazygit
    dev.direnv
    dev.infra
    lang.c
    lang.go
    lang.rust
    agent.claude-code
    agent.opencode
  ];
}
