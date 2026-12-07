{
  den.aspects.lang.c.lazyvim-extras = [ "lang.clangd" ];
  den.aspects.lang.c.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.gcc ];
    };
}
