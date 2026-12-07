{
  den.aspects.gaming.steam.unfree = [
    "steam"
    "steam-unwrapped"
  ];

  # Games are re-downloadable; Proton prefixes (compatdata) hold saves and settings.
  den.aspects.gaming.steam.backup = {
    home.exclude = [
      ".local/share/Steam/*"
      ".steam/"
      ".steampid"
      ".steampath"
    ];
    home.include = [
      ".local/share/Steam/steamapps/compatdata/"
      ".config/unity3d" # game saves (Overcooked)
    ];
  };

  den.aspects.gaming.steam.nixos =
    { pkgs, ... }:
    {
      programs.steam = {
        enable = true;
        remotePlay.openFirewall = true;
        dedicatedServer.openFirewall = true;
        extraCompatPackages = [ pkgs.proton-ge-bin ];
      };
      programs.gamemode.enable = true;

      environment.systemPackages = [ pkgs.steam-run ];
    };
}
