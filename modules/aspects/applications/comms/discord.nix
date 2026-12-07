{
  den.aspects.applications.comms.discord.unfree = [
    "discord"
    "discord-unwrapped"
  ];
  den.aspects.applications.comms.discord.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.discord ];
    };
}
