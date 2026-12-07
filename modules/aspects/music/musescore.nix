{
  den.aspects.music.musescore.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.musescore ];
    };
}
