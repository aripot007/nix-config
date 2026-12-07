{
  # Split timers.
  den.aspects.gaming.speedrun.homeManager =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        flitter
        libresplit
      ];
    };
}
