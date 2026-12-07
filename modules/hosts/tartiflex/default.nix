{ inputs, den, ... }:
{
  den.hosts.x86_64-linux.tartiflex.users.aristide = { };

  den.aspects.tartiflex = {
    includes = [
      den.aspects.profiles.workstation
      den.aspects.secrets.sops
    ];

    nixos = {
      # TODO(phase 3): backups, secrets and the backups group move into aspects.
      imports = [
        ./_nixos/rustic.nix
        ./_nixos/backups.nix
        ./_nixos/secrets.nix
      ];
      users.groups.backups.name = "backups";

      sops.defaultSopsFile = ../../../secrets/hosts/tartiflex.yaml;

      system.stateVersion = "25.11";
    };
  };
}
