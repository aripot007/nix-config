{ inputs, ... }:
{
  # LUKS + LVM: btrfs (root wiped on boot, /nix, /home, /persist, /logs), swap, ext4 (/ext4).
  # TODO(phase 3): impermanence moves into the storage.impermanence aspect.
  den.aspects.tartiflex.nixos.imports = [
    inputs.disko.nixosModules.disko
    ./_nixos/disko-config.nix
    inputs.impermanence.nixosModules.impermanence
    ./_nixos/impermanence.nix
  ];
}
