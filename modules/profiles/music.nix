{ den, ... }:
{
  # Music production environment
  den.aspects.profiles.music.includes = with den.aspects; [
    audio.musnix
    music.reaper
    music.musescore
    music.tidal
    music.strudel
    music.midi
  ];
}
