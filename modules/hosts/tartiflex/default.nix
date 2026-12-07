{ inputs, den, ... }:
{
  den.hosts.x86_64-linux.tartiflex.users.aristide = { };

  den.aspects.tartiflex = {
    includes = [ den.aspects.profiles.workstation ];

    nixos = {
      # TODO(phase 3): backups, secrets and the backups group move into aspects.
      imports = [
        inputs.sops-nix.nixosModules.sops
        ./_nixos/rustic.nix
        ./_nixos/backups.nix
        ./_nixos/secrets.nix
      ];
      users.groups.backups.name = "backups";

      system.stateVersion = "25.11";
    };
  };
}
