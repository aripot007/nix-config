{
  den.aspects.music.reaper.unfree = [ "reaper" ];
  den.aspects.music.reaper.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.reaper ];
    };
}
