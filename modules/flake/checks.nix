{ inputs, ... }:
# `nix flake check`: every NixOS host and home evaluates. Forcing the toplevel / activation
# drvPath instantiates a configuration without building it, which catches every module and
# option error. The string context is discarded so the check never builds the closure (and
# stays usable for hosts of another architecture).
{
  perSystem =
    { pkgs, lib, ... }:
    let
      safeName = lib.replaceStrings [ "@" ] [ "-at-" ];
      evaluates =
        kind: name: drv:
        lib.nameValuePair "${kind}-${safeName name}" (
          pkgs.runCommandLocal "eval-${kind}-${safeName name}" { } ''
            printf '%s\n' ${lib.escapeShellArg (builtins.unsafeDiscardStringContext drv.drvPath)} > "$out"
          ''
        );
    in
    {
      checks =
        lib.mapAttrs' (n: c: evaluates "host" n c.config.system.build.toplevel) (
          inputs.self.nixosConfigurations or { }
        )
        // lib.mapAttrs' (n: c: evaluates "home" n c.activationPackage) (
          inputs.self.homeConfigurations or { }
        );
    };
}
