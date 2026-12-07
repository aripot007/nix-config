{ den, ... }:
{
  # Every NixOS host.
  den.aspects.profiles.base.includes = with den.aspects; [
    den.batteries.hostname
    system.nix
    system.boot
    system.sudo
    system.locale
    system.users
    system.packages
    network.firewall
    network.tailscale
  ];
}
