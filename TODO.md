# TODO

## Next

- [ ] First run of the backup timer: `sudo systemctl start rustic-backup`, then
      `journalctl -u rustic-backup` and `sudo rustic -P backup-standard snapshots`. Expect a large
      first standard snapshot (browser profiles and Steam saves were never backed up before).

- [ ] `gaming.wine` (umu + `play`): first `play` online (umu fetches the Steam Linux Runtime),
      then confirm a DX11 and a DX12 game run, a run with networking off, and a Japanese visual
      novel with `LANG=ja_JP.UTF-8` in its `play.env`.
- [ ] `gaming.heroic`: log in to Epic and GOG, check `GE-Proton-nix` is listed as a Wine version,
      run one game with it, then confirm its saves land under
      `~/Games/Heroic/Prefixes/<game>/drive_c/users/` (the only part of a prefix backed up).
- [ ] Decide on `~/.wine` (931 MB, now excluded from backups): move games into `~/Games/<game>`
      or delete it.

- [ ] `ai.llama-server`: move the model to `~/.local/share/models/`, `systemctl --user start
      llama-server@Hy-MT3-1.8B-Q4_K_M`, then point LunaTranslator (under umu) at
      `http://127.0.0.1:8080/v1` and check it translates.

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
- [ ] **nixos-unstable carries nixpkgs 6199c76f81** (discord updater fix, #596428) → drop the
      `build_info.json` backport in `applications.comms.discord`. Check #598925 (wrapper flags the
      fix dropped) landed too.
