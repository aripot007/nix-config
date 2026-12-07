{ inputs, ... }:
let
  # Persistent filesystems, by the `store` name used in `persist` entries.
  stores = {
    state = "/persist";
    logs = "/logs";
  };
in
{
  # Impermanent root: everything not listed in the `persist` quirk is gone after a reboot
  # (see storage.btrfs-rollback for the wipe itself). Each store must be its own filesystem on
  # the host.
  den.aspects.storage.impermanence = {
    persist = [
      {
        directories = [ "/var/lib/nixos" ];
        files = [ "/etc/machine-id" ];
      }
      {
        store = "logs";
        directories = [ "/var/log" ];
      }
    ];

    nixos =
      {
        lib,
        pkgs,
        persist,
        ...
      }:
      let
        entries = lib.flatten persist;
        storeOf = e: e.store or "state";
        inStore = name: lib.filter (e: storeOf e == name) entries;
        used = lib.unique (map storeOf entries);
        collect = field: es: lib.unique (lib.concatMap (e: e.${field} or [ ]) es);
      in
      {
        imports = [ inputs.impermanence.nixosModules.impermanence ];

        assertions = map (name: {
          assertion = stores ? ${name};
          message = "persist: unknown store \"${name}\" (known: ${lib.concatStringsSep ", " (lib.attrNames stores)})";
        }) used;

        fileSystems = lib.genAttrs (map (n: stores.${n}) (lib.filter (n: stores ? ${n}) used)) (_: {
          neededForBoot = true;
        });

        environment.persistence = lib.listToAttrs (
          map (
            name:
            lib.nameValuePair stores.${name} {
              hideMounts = true;
              directories = collect "directories" (inStore name);
              files = collect "files" (inStore name);
            }
          ) (lib.filter (n: stores ? ${n}) used)
        );

        environment.systemPackages = [
          (pkgs.writeShellApplication {
            name = "fs-diff";
            runtimeInputs = [ pkgs.btrfs-progs ];
            text = builtins.readFile ./fs-diff.sh;
          })
        ];
      };
  };
}
