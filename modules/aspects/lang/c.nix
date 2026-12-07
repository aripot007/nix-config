{
  den.aspects.lang.c.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.gcc ];
    };
}
