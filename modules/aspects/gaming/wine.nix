{
  den.aspects.gaming.wine.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.wineWow64Packages.stable ];
    };
}
