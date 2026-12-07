# TODO

## Now: den migration (branch `den-migration`, phases in PLAN.md)

- [x] Phase 1: den skeleton on 26.05, outputs identical to master; nixfmt commit
- [x] Phase 2: split into aspects, outputs identical
- [x] Phase 3: `persist` / `persistHome` / `backup` / `unfree` quirks, backup timer, `fs-diff`
- [x] Phase 4: host schema (`stateVersion`, `storage.noCoWPartition`)
- [x] Phase 5: nvim on lazyvim-nix + `lang.*` aspects
      - [ ] after the first `home-manager switch`: `rm -r ~/Projects/nix/config/nvim` (old
            out-of-store config, left untracked on disk so nvim keeps working until then)
- [x] Phase 6: `flakePath`, `/etc/nixos` + `~/.config/home-manager` symlinks
      - [ ] after the first switch of both: `rm ~/.config/nixos` (compat symlink)
- [x] Phase 7: nixos-unstable + home-manager master
- [x] Phase 8: flake checks
- [ ] Switch system + home, reboot, check `fs-diff` and the backup timer, merge into master,
      delete PLAN.md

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
- [ ] rustic: schedule `prune` (the timer only runs `forget`, so the repo never shrinks).
- [ ] rustic: snapshots from the old `backup-btrfs` profile carry no tier tag, so tier
      `forget` never touches them. Tag or forget them by hand once the new tiers have history.
- [ ] Rollback script (`storage.btrfs-rollback`, pre-existing): `delete_subvolume_recursively`
      joins `dirname "$1"` with `btrfs subvolume list -o` paths, which are relative to the fs
      top. Wrong for `old_rootfs/@…` snapshots holding nested subvolumes (e.g. systemd's
      `/var/lib/machines`), so their 15-day cleanup fails. Check `old_rootfs/` for leftovers.
- [ ] Persist `/var/lib/systemd/credential.secret` (den impermanence pitfall): without it,
      systemd-creds secrets encrypted to the host key break on every boot. Unused today?
- [ ] `pkgs.libX11.dev` in the tartiflex home has no known purpose (carried over as-is):
      find what needs it, move it to that aspect or drop it.

## Deferred, revisit when the trigger hits

- [ ] **Server or second personal machine arrives** → `modules/hosts/<name>/`, its own age key and
      `.sops.yaml` creation rule, `profiles/server.nix` for the server.
- [ ] **A remote host needs a standalone home** → `modules/homes/`, including `profiles.dev`.
