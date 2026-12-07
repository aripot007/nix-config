{
  # Installed to try out, not in daily use yet. The KDL config is niri's default with local tweaks.
  den.aspects.desktop.niri.homeManager =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        niri
        xwayland-satellite
      ];

      xdg.configFile."niri/config.kdl" = {
        source = pkgs.replaceVars ./niri.kdl {
          DEFAULT_AUDIO_SINK = null;
          DEFAULT_AUDIO_SOURCE = null;
        };
      };
    };
}
