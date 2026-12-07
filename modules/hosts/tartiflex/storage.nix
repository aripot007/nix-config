{ inputs, den, ... }:
{
  # LUKS + LVM: btrfs (root wiped on boot, /nix, /home, /persist, /logs), swap, ext4 (/ext4).
  den.aspects.tartiflex = {
    includes = with den.aspects; [
      storage.impermanence
      storage.btrfs-rollback
    ];

    nixos.imports = [
      inputs.disko.nixosModules.disko
      ./_nixos/disko-config.nix
    ];
  };
}
