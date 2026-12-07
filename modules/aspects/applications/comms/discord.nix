{
  den.aspects.applications.comms.discord.unfree = [ "discord" ];
  den.aspects.applications.comms.discord.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.discord ];
    };
}
