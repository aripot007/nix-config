{ den, ... }:
{
  # Graphical NixOS machines. User-side desktop apps are in profiles.desktop-home.
  den.aspects.profiles.workstation.includes = with den.aspects; [
    profiles.base
    network.networkmanager
    network.avahi
    network.vpn
    desktop.printing
    desktop.fonts
    desktop.gnome
    audio.musnix
  ];
}
