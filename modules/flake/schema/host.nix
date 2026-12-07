{ den, ... }:
{
  # Typed per-host values, read in aspects as `host.<option>`.
  den.schema.host.isStrict = true;
  den.schema.host.imports = [
    (
      { lib, ... }:
      {
        options.stateVersion = lib.mkOption {
          type = lib.types.str;
          description = ''
            system.stateVersion: the NixOS release this host was installed with. Fixed at
            install time; never bump it to follow upgrades. No default, so a new host must set it.
          '';
        };

        options.storage.noCoWPartition = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          example = "/ext4";
          description = ''
            Mountpoint of a filesystem without copy-on-write (ext4, xfs), for data that performs
            badly on btrfs: VM images, container storage. Aspects place such data under it when
            set, and otherwise keep it on the root filesystem (persisted where needed). Data
            there is neither persisted by impermanence nor backed up.
          '';
        };
      }
    )
  ];

  den.aspects.system.state-version.nixos =
    { host, ... }:
    {
      system.stateVersion = host.stateVersion;
    };
  den.schema.host.includes = [ den.aspects.system.state-version ];
}
