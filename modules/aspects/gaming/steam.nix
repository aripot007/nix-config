{
  den.aspects.gaming.steam.unfree = [
    "steam"
    "steam-unwrapped"
  ];

  # Saves only: game installs, downloads, shader caches and the Steam runtime are
  # re-downloadable. Windows games save inside their Proton prefix, under the steamuser profile
  # (AppData, Documents, Saved Games); the rest of each prefix is a generated Windows runtime.
  den.aspects.gaming.steam.backup = {
    home.exclude = [
      ".local/share/Steam/*"
      ".steam/"
      ".steampid"
      ".steampath"
    ];
    home.include = [
      ".local/share/Steam/userdata/" # Steam Cloud and local saves, per-game config, screenshots
      ".local/share/Steam/steamapps/compatdata/*/pfx/drive_c/users/steamuser/"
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
