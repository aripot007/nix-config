{ den, ... }:
{
  den.hosts.x86_64-linux.tartiflex = {
    stateVersion = "25.11";
    storage.noCoWPartition = "/ext4";
    users.aristide = { };
  };

  den.aspects.tartiflex = {
    includes = with den.aspects; [
      profiles.workstation
      secrets.sops
      backup.rustic
    ];

    # Transition default: back up all of /persist and /home (minus excludes) until home
    # impermanence lands and only aspect-declared paths are backed up.
    backup.include = [
      "/persist"
      "/home"
    ];

    nixos = {
      sops.defaultSopsFile = ../../../secrets/hosts/tartiflex.yaml;
    };
  };
}
