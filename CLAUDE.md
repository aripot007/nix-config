# NixOS + home-manager config

Flake built on [den](https://den.denful.dev) (flake-parts + import-tree over `modules/`). Hosts:
`tartiflex` (NixOS, Framework 16, impermanent root). Home-manager runs **standalone** on NixOS
hosts: the host user is account-only, the home is `aristide@<host>`. Planned: a server, a second
personal machine, standalone homes for remote hosts.

- **[DEN.md](DEN.md)**: read before adding or moving an aspect, declaring a host or home, or
  touching quirks or host schema. Verified gotchas and standing decisions.
- **[TODO.md](TODO.md)**: open work. Update it as items land.
- **[PLAN.md](PLAN.md)**: the den migration plan and its decisions, while the `den-migration`
  branch is open. Deleted at merge.

## Layout

Aspect names mirror their path: `modules/aspects/virt/docker.nix` → `den.aspects.virt.docker`.
`modules/flake/` is framework wiring (schema, quirks, defaults, checks), `modules/hosts/<host>/`
holds everything specific to one machine (every file there extends `den.aspects.<host>`; plain
NixOS files sit under `_nixos/`), `modules/users/` the user aspects, `modules/profiles/`
include-only bundles, `modules/homes/` standalone-only homes. `pkgs/` and `skills/` stay outside
`modules/` so import-tree ignores them.

## Working rules

- `git add` new files before any `nix` command: flakes ignore untracked files, and a missed
  `git add` looks exactly like "my change had no effect".
- The user runs every `nixos-rebuild switch`, `home-manager switch` and reboot. Build, diff, and
  report instead.
- Prove refactors are no-ops: compare the `toplevel` and `activationPackage` store paths before
  and after. When they legitimately move, show `nix store diff-closures old new` and explain each
  line.
- Before any change to persistence reaches a switch, diff the generated
  `environment.persistence` against the previous generation: a path dropped from it is wiped at
  the next boot.
- Commit per logical step on the working branch; never push.

## Commands

```bash
nix build .#nixosConfigurations.tartiflex.config.system.build.toplevel
nix build '.#homeConfigurations."aristide@tartiflex".activationPackage'
nix flake check
nix fmt
nix eval --json .#nixosConfigurations.tartiflex.config.environment.persistence
```
