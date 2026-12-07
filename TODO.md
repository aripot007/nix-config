# TODO

## Now: den migration (branch `den-migration`, phases in PLAN.md)

- [x] Phase 1: den skeleton on 26.05, outputs identical to master; nixfmt commit
- [x] Phase 2: split into aspects, outputs identical
- [ ] Phase 3: `persist` / `persistHome` / `backup` / `unfree` quirks, backup timer, `fs-diff`
- [ ] Phase 4: host schema (`stateVersion`, `storage.noCoWPartition`)
- [ ] Phase 5: nvim on lazyvim-nix + `lang.*` aspects
- [ ] Phase 6: `flakePath`, `/etc/nixos` + `~/.config/home-manager` symlinks, drop the
      `~/.config/nixos` compat symlink
- [ ] Phase 7: nixos-unstable + home-manager master
- [ ] Phase 8: flake checks; switch, reboot, `fs-diff`, merge

## Backlog

- [ ] Enable docker and libvirt on tartiflex, storing data under `host.storage.noCoWPartition`.
- [ ] Cap journald size (`SystemMaxUse`); check what else writes to `/logs` first.
- [ ] Notify the desktop session when a backup run fails (today: failed unit + journal only).
- [ ] Triage `~/Projects` for the backup tier: most is on GitHub, some is large.
- [ ] Confirm the sops age key (`/persist/secrets/sops-key.txt`) is stored off-machine; restoring
      a backup needs it.
- [ ] Share aspects with the work repo (nvim, `lang.*`, git, direnv, agents) through a den
      namespace flake (`inputs.den.namespace`), instead of two drifting copies.
- [ ] Impermanent home: consume `persistHome`; back up aspect-declared paths only.
- [ ] Consider nh (diff before switch, `nh clean`).
- [ ] `pkgs.libX11.dev` in the tartiflex home has no known purpose (carried over as-is):
      find what needs it, move it to that aspect or drop it.

## Deferred, revisit when the trigger hits

- [ ] **Server or second personal machine arrives** → `modules/hosts/<name>/`, its own age key and
      `.sops.yaml` creation rule, `profiles/server.nix` for the server.
- [ ] **A remote host needs a standalone home** → `modules/homes/`, including `profiles.dev`.
