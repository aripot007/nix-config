{ den, ... }:
{
  # Graphical user environment, for aristide@<workstation>.
  den.aspects.profiles.desktop-home.includes = with den.aspects; [
    desktop.sway
    desktop.niri
    applications.browser.firefox
    applications.browser.chromium
    applications.terminal.kitty
    applications.comms.discord
    applications.media.obs
    gaming.steam
    gaming.creamlinux
    gaming.speedrun
    gaming.wine
    gaming.minecraft
    music.reaper
    music.musescore
    music.tidal
    music.strudel
  ];
}
