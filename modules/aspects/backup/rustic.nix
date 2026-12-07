{
  # rustic backups of btrfs snapshots, built from the `backup` quirk.
  #
  # Every run snapshots (read-only) each btrfs subvolume holding an included path, backs up
  # from the snapshots, then deletes them. One rustic profile per tier, /etc/rustic/backup-<tier>.toml,
  # loading the repository from /etc/rustic/repo.toml (sops template):
  #
  #   sudo rustic -P backup-standard backup     # one tier by hand
  #   sudo rustic -P backup-standard snapshots
  #   systemctl start rustic-backup             # every tier + forget, as the timer does
  #
  # Tiers:
  # - standard: everything in the included subvolumes ("*"), minus excludes, plus re-includes.
  # - critical: only its included paths, minus its excludes; longer retention.
  #
  # Glob order: rustic applies globs in order, the last match winning. Entries come from many
  # aspects in no fixed order, so globs are sorted general → specific: by path depth, then
  # wildcards before literal names, then excludes before includes. A deeper include thereby
  # re-includes a path inside a broader exclude ("!~/.config/*" then "~/.config/dconf").
  den.aspects.backup.rustic = {
    # The timer's last-run stamps, so Persistent=true survives the root wipe.
    persist.directories = [ "/var/lib/systemd/timers" ];

    nixos =
      {
        config,
        lib,
        pkgs,
        backup,
        ...
      }:
      let
        tiers = {
          critical = {
            keep-daily = 30;
            keep-weekly = 8;
            keep-monthly = 12;
          };
          standard = {
            keep-daily = 14;
            keep-weekly = 4;
            keep-monthly = 3;
          };
        };

        mountDir = "/tmp/btrfs-backups/subvolumes";
        snapshotsDir = "${mountDir}/rustic-backup-snapshots";

        entries = lib.flatten backup;
        tierOf = e: e.tier or "standard";

        homeDir =
          e:
          if e ? user then
            config.users.users.${e.user}.home
          else
            throw "backup: an entry with `home` paths was emitted outside a user scope: ${builtins.toJSON e}";
        paths = field: e: (e.${field} or [ ]) ++ map (p: "${homeDir e}/${p}") (e.home.${field} or [ ]);

        # btrfs mounts we can snapshot: mountpoint → { device; subvol; }. The root (wiped on
        # boot) and /nix (reproducible) are never backed up.
        btrfsMounts = lib.filterAttrs (m: v: v != null && m != "/" && m != "/nix") (
          lib.mapAttrs (
            _: fs:
            let
              opt = lib.findFirst (lib.hasPrefix "subvol=") null fs.options;
            in
            if fs.fsType == "btrfs" && opt != null then
              {
                inherit (fs) device;
                subvol = lib.removePrefix "subvol=" opt;
              }
            else
              null
          ) config.fileSystems
        );
        mountOf =
          path:
          let
            matches = lib.filter (m: path == m || lib.hasPrefix "${m}/" path) (lib.attrNames btrfsMounts);
          in
          if matches == [ ] then
            throw "backup: ${path} is not on a backed-up btrfs subvolume (${lib.concatStringsSep ", " (lib.attrNames btrfsMounts)})"
          else
            lib.last (lib.sort (a: b: lib.stringLength a < lib.stringLength b) matches);
        inSnapshot =
          path:
          let
            m = mountOf path;
          in
          "${snapshotsDir}/${btrfsMounts.${m}.subvol}${lib.removePrefix m path}";

        allIncludes = lib.concatMap (paths "include") entries;
        subvols = lib.unique (map (p: btrfsMounts.${mountOf p}.subvol) allIncludes);
        devices = lib.unique (map (p: btrfsMounts.${mountOf p}.device) allIncludes);
        device =
          assert lib.assertMsg (
            lib.length devices <= 1
          ) "backup: included paths span several btrfs devices (${toString devices}), unsupported";
          lib.head devices;

        # General → specific; see the header.
        globKey =
          g:
          let
            path = lib.removePrefix "!" g;
          in
          [
            (lib.length (lib.filter (s: s != "") (lib.splitString "/" path)))
            (if lib.hasInfix "*" path then 0 else 1)
            (if lib.hasPrefix "!" g then 0 else 1)
            path
          ];
        cmp =
          a: b:
          if a < b then
            -1
          else if a > b then
            1
          else
            0;
        sortGlobs = lib.sort (a: b: lib.compareLists cmp (globKey a) (globKey b) < 0);

        tierEntries = t: lib.filter (e: tierOf e == t) entries;
        excludes = es: map (p: "!${inSnapshot p}") (lib.concatMap (paths "exclude") es);
        includes = es: map inSnapshot (lib.concatMap (paths "include") es);

        # rustic, like gitignore, never descends into an excluded directory, so including a path
        # below one has no effect on its own. For each include under an excluded ancestor,
        # re-include every directory from that ancestor down and exclude its other children
        # ("A", "!A/*", "A/B", "!A/B/*", …, path): the exclude keeps its meaning around the path.
        globRegex =
          g:
          lib.replaceStrings [ "\\*" ] [ "[^/]*" ] (
            lib.escapeRegex (lib.removeSuffix "/" (lib.removePrefix "!" g))
          );
        reincludeChain =
          excludeGlobs: path:
          let
            parts = lib.filter (s: s != "") (
              lib.splitString "/" (lib.removePrefix snapshotsDir (lib.removeSuffix "/" path))
            );
            ancestors = map (n: "${snapshotsDir}/${lib.concatStringsSep "/" (lib.take n parts)}") (
              lib.range 1 (lib.length parts - 1)
            );
            excluded = a: lib.any (g: builtins.match (globRegex g) a != null) excludeGlobs;
            from = lib.findFirst (i: excluded (lib.elemAt ancestors i)) null (
              lib.range 0 (lib.length ancestors - 1)
            );
          in
          lib.optionals (from != null) (
            lib.concatMap (a: [
              a
              "!${a}/*"
            ]) (lib.drop from ancestors)
          );
        withChains =
          es:
          let
            ex = excludes es;
            inc = includes es;
          in
          ex ++ inc ++ lib.concatMap (reincludeChain ex) inc;

        hooks = {
          run-before = [ "${prepare}/bin/prepare_btrfs_backup" ];
          run-finally = [ "${cleanup}/bin/cleanup_btrfs_backup" ];
        };

        snapshot = {
          standard =
            es:
            lib.optional (es != [ ]) {
              sources = [ snapshotsDir ];
              as-path = "/btrfs/";
              globs = [ "*" ] ++ sortGlobs (lib.unique (withChains es));
              inherit hooks;
            };
          critical =
            es:
            lib.optional (es != [ ]) {
              sources = lib.unique (includes es);
              globs = sortGlobs (lib.unique (excludes es));
              inherit hooks;
            };
        };

        profile = t: {
          global.use-profiles = [ "repo" ];
          backup = {
            tags = [ t ];
            snapshots = snapshot.${t} (tierEntries t);
          };
          forget = {
            filter-tags = [ t ];
          }
          // tiers.${t};
        };

        unknownTiers = lib.subtractLists (lib.attrNames tiers) (lib.unique (map tierOf entries));
        toml = pkgs.formats.toml { };

        prepare = pkgs.writeShellApplication {
          name = "prepare_btrfs_backup";
          runtimeInputs = [
            pkgs.btrfs-progs
            pkgs.mount
            pkgs.e2fsprogs
          ];
          text = ''
            echo "Preparing BTRFS backups ..."

            mkdir -p "${mountDir}"

            mount -o subvol=/ ${device} ${mountDir}

            mkdir -p "${snapshotsDir}"

            prepare_subvolume() {
              echo "Preparing $1 subvolume"
              local snapshot_dir
              snapshot_dir="${snapshotsDir}/$1"

              if [[ -e "$snapshot_dir" ]]; then
                echo "Deleting previous snapshot $snapshot_dir"
                btrfs subvolume delete "$snapshot_dir"
              fi

              btrfs subvolume snapshot -r "${mountDir}/$1" "$snapshot_dir"

              # Save attributes
              pushd "${snapshotsDir}"
              lsattr -Ra "$1" 2>/dev/null | sed -E '/^\S+:$/d; /^\s*$/d; /\/\.\.?$/d; /^-+\s/d' > "$1.attributes"
              popd
              echo "Finished preparing $1 subvolume"
            }

            ${lib.concatMapStringsSep "\n" (s: ''prepare_subvolume "${s}"'') subvols}
          '';
        };

        cleanup = pkgs.writeShellApplication {
          name = "cleanup_btrfs_backup";
          runtimeInputs = [
            pkgs.btrfs-progs
            pkgs.umount
            pkgs.busybox
          ];
          text = ''
            echo "Cleaning up BTRFS backups ..."

            cleanup_subvolume() {
              local snapshot_dir
              snapshot_dir="${snapshotsDir}/$1"

              if [[ -e "$snapshot_dir" ]]; then
                btrfs subvolume delete "$snapshot_dir"
              fi

              rm -fv "''${snapshot_dir}.attributes";
            }

            ${lib.concatMapStringsSep "\n" (s: ''cleanup_subvolume "${s}"'') subvols}

            [ -d "${snapshotsDir}" ] && rmdir -v "${snapshotsDir}";

            if [[ -d "${mountDir}" ]]; then
              umount -v "${mountDir}"
            fi
          '';
        };

        activeTiers = lib.filter (t: tierEntries t != [ ]) (lib.attrNames tiers);
      in
      {
        assertions = [
          {
            assertion = unknownTiers == [ ];
            message = "backup: unknown tier(s) ${toString unknownTiers} (known: ${toString (lib.attrNames tiers)})";
          }
        ];

        users.groups.backups = { };

        sops.secrets."backups/repo_url" = { };
        sops.secrets."backups/password" = {
          group = config.users.groups.backups.name;
          mode = "0440";
        };
        sops.templates."remote-creds.toml" = {
          group = config.users.groups.backups.name;
          mode = "0440";
          content = ''
            [repository]
            repository = "${config.sops.placeholder."backups/repo_url"}"
            password-file = "${config.sops.secrets."backups/password".path}"
          '';
        };

        environment.systemPackages = [ pkgs.rustic ];

        environment.etc = {
          "rustic/repo.toml".source = config.sops.templates."remote-creds.toml".path;
        }
        // lib.listToAttrs (
          map (
            t:
            lib.nameValuePair "rustic/backup-${t}.toml" {
              source = toml.generate "backup-${t}.toml" (profile t);
            }
          ) activeTiers
        );

        # Daily, all tiers. Skipped (not failed) when the repository is unreachable, e.g. off
        # the tailnet: ExecCondition exiting 1–254 skips the unit, and the reason is in the journal.
        systemd.services.rustic-backup = {
          description = "rustic backups (${toString activeTiers})";
          after = [ "network-online.target" ];
          wants = [ "network-online.target" ];
          restartIfChanged = false;
          path = [ pkgs.rustic ];
          environment.RUSTIC_CACHE_DIR = "/var/cache/rustic";
          serviceConfig = {
            Type = "oneshot";
            CacheDirectory = "rustic";
            ExecCondition = pkgs.writeShellScript "rustic-repo-reachable" ''
              if ! ${pkgs.coreutils}/bin/timeout 60 ${pkgs.rustic}/bin/rustic -P backup-${lib.head activeTiers} repoinfo >/dev/null; then
                echo "rustic repository unreachable, skipping this run"
                exit 1
              fi
            '';
          };
          script = ''
            rc=0
            ${lib.concatMapStringsSep "\n" (t: ''
              echo "== ${t}"
              rustic -P backup-${t} backup || rc=1
              rustic -P backup-${t} forget || rc=1
            '') activeTiers}
            exit $rc
          '';
        };

        systemd.timers.rustic-backup = {
          wantedBy = [ "timers.target" ];
          timerConfig = {
            OnCalendar = "daily";
            Persistent = true;
            RandomizedDelaySec = "1h";
          };
        };
      };
  };
}
