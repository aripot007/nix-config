{
  den.aspects.applications.comms.discord.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.discord ];
    };
}
