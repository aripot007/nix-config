# den migration plan (draft, pending grill answers)

Branch: `den-migration`. Delete this file when the migration merges; open items move to TODO.md.

## Framework choices

- flake-parts + import-tree over `modules/`, same as the work reference (`inputs.den.flakeModule`).
- den pinned to `github:denful/den/latest` (moves only on releases; v0.x moves fast).
- nixpkgs `nixos-unstable`, home-manager `master`. Drop the separate `nixpkgs-unstable` input
  (only firefox used it).
- Opt in early to the 0.20 user→host content split (`den.migrations.user-host-content.acknowledged`),
  so nothing breaks at the 2027-01-01 deadline. User account settings go in the `user` class.
- Inputs are imported inside the aspect that uses them (`disko`, `impermanence`, `sops-nix`,
  `musnix`, `nixos-hardware`, `lazyvim`), not globally.

## Directory structure

```
flake.nix
CLAUDE.md  DEN.md  TODO.md  README.md
.sops.yaml
secrets/
  hosts/tartiflex.yaml            # was secrets/system.yaml
skills/                           # agent skills, out-of-store symlinked into ~/.claude, ~/.opencode
pkgs/                             # custom derivations, outside modules/ so import-tree skips them
modules/
  flake/                          # framework wiring only
    den.nix                       # flakeModule import, migrations opt-in
    defaults.nix                  # den.default, stateVersions via mkDefault, user classes
    schema/
      host.nix                    # typed host options (storage.*, …)
      user.nix                    # typed user options (flakePath, …)
    quirks.nix                    # every quirk declaration + its contract
    strict.nix                    # den.lib.strict on entity kinds
    checks.nix                    # nix flake check evaluates every host + home
    formatter.nix                 # nixfmt formatter output
  hosts/
    tartiflex/                    # every file here extends den.aspects.tartiflex
      default.nix                 # den.hosts declaration (stateVersion, noCoWPartition) + includes
      hardware.nix                # nixos-hardware fw16, inputmodule, kernel, hardware-configuration
      storage.nix                 # disko import, rollback device names
      home.nix                    # den.aspects."aristide@tartiflex" + den.homes declaration
      _nixos/
        hardware-configuration.nix
        disko.nix
      qmk-keymaps/
    # later: <server>/, <perso>/
  homes/                          # standalone-only homes for remote hosts (later)
  users/
    aristide.nix                  # den.aspects.aristide: identity, groups, profile includes
  profiles/                       # include-only bundles, no config of their own
    base.nix                      # every NixOS host
    workstation.nix               # graphical machines
    dev.nix                       # CLI dev tooling + infra, for `aristide` everywhere
    desktop-home.nix              # graphical user apps, for aristide@<workstation>
    # later: server.nix, remote-home.nix
  aspects/
    system/        boot.nix  nix.nix  locale.nix  sudo.nix
    storage/       impermanence.nix (+ fs-diff command)  btrfs-rollback.nix
    backup/        rustic.nix  _rustic-module.nix
    secrets/       sops.nix
    network/       networkmanager.nix  tailscale.nix  firewall.nix  avahi.nix
    virt/          docker.nix  libvirt.nix
    desktop/
      fonts.nix  printing.nix  gnome.nix
      sway/        default.nix  (config split from home.nix)
      niri/        default.nix  _config.kdl
    audio/         musnix.nix
    apps/
      browser/     firefox.nix  chromium.nix
      comms/       discord.nix
      media/       obs.nix
      terminal/    kitty.nix
    gaming/        steam.nix  minecraft.nix  wine.nix  speedrun.nix  creamlinux.nix
    music/         reaper.nix  musescore.nix
    editor/        nvim.nix  lazyvim/
    lang/          nix.nix  rust.nix  go.nix  lua.nix  …
    dev/           git.nix  direnv.nix  lazygit.nix  infra.nix (kubectl, flux, k9s, terraform)
    agent/         claude-code.nix  opencode.nix  skills.nix
```

Aspect names mirror paths under `modules/aspects/` (`aspects/virt/docker.nix` →
`den.aspects.virt.docker`). Groups avoid den class names (`os`, `user`, `nixos`, `homeManager`, …).

## Cross-aspect data (quirks)

| Quirk | Shape | Producers | Consumer |
|---|---|---|---|
| `persist` | `{ directories?; files?; store ? "state"; }` system paths; `state` → /persist, `logs` → /logs | network.tailscale, network.networkmanager, virt.*, system.* | storage.impermanence → `environment.persistence."/persist"` |
| `persistHome` | same, home-relative | (none yet: `@home` is a persistent subvolume today) | declared now, consumed when a host gets an ephemeral home |
| `backup` | `{ include?; exclude?; tier ? "standard"; }` globs; tiers `critical`, `standard` | anything with valuable state; home apps contribute excludes (steam, chromium, nvim caches) | backup.rustic → one rustic snapshot set per tier |
| `unfree` | package names | steam, discord, reaper, terraform, … | system.nix / HM `allowUnfreePredicate` (or den's `unfree` battery if it composes) |
| `lazyvim-extras` | `"lang.rust"` strings | lang.* | editor.nvim |
| `nvim-plugins` | `{ name; lua; }` | any | editor.nvim |

Persistence and backup stay independent: an aspect emits both when it wants both. Only included
aspects contribute, so a host without `storage.impermanence` never materialises `persist`.

## Per-host configuration (the ext4 partition)

Typed host schema option, read by consumers; null means "use the default location":

```nix
# modules/flake/schema/host.nix
den.schema.host = { lib, ... }: {
  options.storage.noCoWPartition = lib.mkOption {
    type = lib.types.nullOr lib.types.str; default = null;
    description = "Non-CoW filesystem for VM images and container storage.";
  };
};
# modules/hosts/tartiflex/default.nix
den.hosts.x86_64-linux.tartiflex = { users.aristide = { }; storage.noCoWPartition = "/ext4"; };
# modules/aspects/virt/docker.nix
den.aspects.virt.docker = { host, ... }: {
  nixos.virtualisation.docker.daemon.settings = lib.optionalAttrs (host.storage.noCoWPartition != null)
    { data-root = "${host.storage.noCoWPartition}/docker"; };
  persist = lib.optional (host.storage.noCoWPartition == null) { directories = [ "/var/lib/docker" ]; };
};
```

When the partition is set, docker/libvirt data lands there: no persist entry needed (it's its own
filesystem), no backup. When null, data stays on the root and gets a persist entry.
Escalation path if per-aspect tunables multiply: den's "aspect settings" pattern (the work
reference already has `_settings-type.nix`).

## Repo location and commands without paths

- Repo at `~/Projects/nix/config`, user-owned; `~/.config/nixos` is a temporary symlink to it
  until phase 6.
- One source of truth: `flakePath` user schema option, used for
  - `/etc/nixos` → repo symlink, so `nixos-rebuild switch --sudo` needs no path (it evaluates as
    the user and only escalates to activate, so root never reads the user-owned git repo),
  - `~/.config/home-manager` → repo symlink, so `home-manager switch` needs no path,
  - out-of-store symlinks (skills).
- The first switch after phase 6 needs `--flake ~/Projects/nix/config` once.

## Phases (each a commit or a few, each proven by build + closure diff)

0. Docs: CLAUDE.md, DEN.md (seeded from the work reference's verified gotchas), TODO.md.
1. Skeleton, still on 26.05: flake-parts + den; host declared in den; existing files moved under
   `hosts/tartiflex/_nixos/` and imported verbatim. Prove `toplevel` and `activationPackage`
   store paths are unchanged versus master.
2. Split into aspects, group by group. Each step must keep the store paths identical (or a
   closure diff that's explainable: ordering only).
3. Quirks: `persist` (rewrite impermanence), `backup` (rewrite rustic globs), `unfree`.
   Diff generated `/etc/rustic/*.toml` and persistence lists against phase 2.
4. Host schema + `storage.noCoWPartition`; add `virt.docker` / `virt.libvirt` (new behavior).
5. nvim (per grill answer) + `lang.*` aspects with `lazyvim-extras`.
6. `flakePath`, `/etc/nixos` + `~/.config/home-manager` symlinks; drop the `~/.config/nixos`
   compat symlink.
7. Switch to nixos-unstable / HM master. Separate commit so a rollback is one revert.
8. flake checks; user switches, reboots, checks `fs-diff`; merge to master.

Phase 1–2 on stable first means the no-op proof is meaningful; bumping channels at the same time
would hide regressions in the noise.

## Extending later

- Server: `hosts/<server>/` + `profiles/server.nix`; shares base, storage, backup, secrets aspects.
- Personal computer: `hosts/<name>/` + `profiles/workstation.nix`.
- Remote standalone homes: `den.homes.<system>."aristide@<host>"` in `homes/`, including
  `profiles/dev.nix`; no NixOS host declared, so `host`-parametric aspects stay inert there.

## Decisions (grill round 1)

- HM stays standalone: host user `classes = [ "user" ]` + `den.homes.x86_64-linux."aristide@tartiflex"`.
  Spike `pipe.expose` for home→host backup entries at the start of phase 3.
- Repo moves to `~/Projects/nix/config`.
- nvim → lazyvim-nix, merged with the work config; conflicts go to the user.
- Restructure on 26.05 first (no-op proof), unstable last as its own commit.
- den pinned to `/latest`; opt in to the 0.20 user→host split now.
- Backups: tiers `critical` (daily 30, weekly 8, monthly 12) and `standard` (daily 14, weekly 4,
  monthly 3); no bulk tier. Keep "all of @persist + @home minus excludes" as the default during
  the transition, plus aspect-declared entries. Long-term: aspect-declared only (home impermanence).
- Declare `persist` and `persistHome` now.
- Host option `storage.noCoWPartition` (nullable mountpoint). Docker/libvirt enablement → backlog.
- Port GNOME, Sway, Niri unchanged.
- framework-16 bits live in the host folder, not `aspects/hardware/`.
- Add CLAUDE.md, DEN.md, TODO.md.

## Decisions (grill round 2)

- No nh: plain `nixos-rebuild switch --sudo` + `home-manager switch`, via `/etc/nixos` and
  `~/.config/home-manager` symlinks to `flakePath`. nh → backlog.
- `persist` entries carry `store` (default `"state"` → `/persist`; `"logs"` → `/logs`).
  journald size cap → backlog.
- Backup timer: daily, `Persistent=true`, `ExecCondition` = `rustic repoinfo` with timeout
  (unreachable → skipped + journal line). Failure notification → backlog.
- nvim: keep fugitive, autosave, extend-dial, gitcommit ftplugin, `ai.claudecode`. Drop PrDesc,
  rdl, gitlab-nvim, log-levels.
- Shared aspects copied from the work repo; sharing via a den namespace flake → backlog.
- Formatter: nixfmt (separate commit after phase 1); `formatter` output; nil formats with nixfmt.
- `aristide` → `profiles.dev` (CLI + infra tools). `aristide@tartiflex` → `profiles.desktop-home`
  (browsers, kitty, OBS, discord, sway/niri user config, gaming, music).
- `critical` tier: `~/Documents`, `/persist/secrets`. `~/Projects` stays standard → backlog to
  triage. Backlog: confirm the age key is stored off-machine.
- `secrets/system.yaml` → `secrets/hosts/tartiflex.yaml`; `.sops.yaml` regex updated.

## Decisions (grill round 3)

- I commit per phase on `den-migration`, never push. User reviews and merges.
- I build and diff (`nix store diff-closures`, generated persistence + rustic config); the user
  does every switch and reboot.
- Merge gate: phases 1–8 done, switched + rebooted on the branch, `fs-diff` clean. Before the
  phase 3 switch, verify the generated persistence list equals today's (modulo intended changes).
- Repo moved now; compat symlink at `~/.config/nixos` until phase 6.
- `stateVersion` is a required, defaultless host and home option.
- Drop the unused `niri` flake input.
- `fs-diff.sh` becomes the `fs-diff` command of `storage.impermanence`.

## Backlog seeds (→ TODO.md in phase 0)

- nh; journald size cap; backup failure notification; docker + libvirt on tartiflex; share
  aspects with the work repo via a den namespace flake; triage `~/Projects` backup tier; confirm
  the sops age key is stored off-machine; home impermanence.

