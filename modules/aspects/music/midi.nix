{
  den.aspects.music.midi.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.fluidsynth ];
    };
}
