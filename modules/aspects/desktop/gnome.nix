{
  # GNOME on GDM: the daily session. GDM also offers the sway and niri sessions.
  den.aspects.desktop.gnome.nixos.services = {
    xserver.enable = true;
    displayManager.gdm.enable = true;
    desktopManager.gnome.enable = true;
  };
}
