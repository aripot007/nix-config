{
  # Wipes the root subvolume at every boot by restoring a blank snapshot, keeping the dirty root
  # as a read-only snapshot in old_rootfs/ for 15 days (that is where to recover a path that
  # should have been persisted).
  #
  # Derived from fileSystems."/": the btrfs device and the root subvolume (subvol=@rootfs);
  # the blank snapshot is @blank-<name> (@blank-rootfs), created by disko's postCreateHook.
  den.aspects.storage.btrfs-rollback.nixos =
    {
      config,
      lib,
      utils,
      ...
    }:
    let
      fs = config.fileSystems."/";
      device = fs.device;
      deviceUnit = "${utils.escapeSystemdPath device}.device";
      subvolOpt = lib.findFirst (lib.hasPrefix "subvol=") null fs.options;
      root = lib.removePrefix "subvol=" subvolOpt;
      blank = "@blank-${lib.removePrefix "@" root}";
    in
    {
      assertions = [
        {
          assertion = fs.fsType == "btrfs" && subvolOpt != null;
          message = "storage.btrfs-rollback needs / on a btrfs subvolume (subvol=… in its options).";
        }
      ];

      boot.initrd.systemd.services.rollback = {
        description = "Rollback BTRFS root subvolume";
        wantedBy = [ "initrd.target" ];
        requires = [ deviceUnit ];
        after = [
          "local-fs-pre.target"
          deviceUnit
        ];
        before = [ "sysroot.mount" ];
        unitConfig.DefaultDependencies = "no";
        serviceConfig.Type = "oneshot";
        script = ''
          mkdir -p /mnt

          echo "Rolling back rootfs to blank state"
          mount -o subvol=/ ${device} /mnt

          # Create a snapshot of the dirty rootfs
          if [[ -e /mnt/${root} ]]; then
              mkdir -p /mnt/old_rootfs
              rootfs_date=$(date --date="@$(stat -c %Y /mnt/${root})" "+%Y-%m-%d_%H-%M-%S")
              timestamp=$(date "+%s")
              btrfs subvolume snapshot -r /mnt/${root} "/mnt/old_rootfs/@''${rootfs_date}_$timestamp"
          fi

          # Recursively delete all nested subvolumes inside a subvolume snapshot
          delete_subvolume_recursively() {
              echo "Recursively deleting $1 subvolume ..."
              root=$(dirname "$1")
              btrfs subvolume list -o "$1" |
              cut -f9 -d' ' |
              while read subvolume; do
                  full_path=''${root}/''${subvolume}
                  echo "+ Deleting $full_path subvolume ..."
                  btrfs subvolume delete "$full_path"
              done &&
              echo "=> Deleting $1 subvolume ..." &&
              btrfs subvolume delete "$1"
          }

          echo "Restoring blank ${root} ..."
          if [[ -e /mnt/${root} ]]; then
              delete_subvolume_recursively "/mnt/${root}"
          fi
          btrfs subvolume snapshot /mnt/${blank} /mnt/${root}

          echo "Cleaning up old rootfs backup snapshots ..."
          for i in $(find /mnt/old_rootfs/ -maxdepth 1 -mtime +15); do
              delete_subvolume_recursively "$i"
          done

          umount /mnt
        '';
      };
    };
}
