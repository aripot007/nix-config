{
  # Epic, GOG and Amazon games. Games and their Wine prefixes go to Heroic's default
  # ~/Games/Heroic (games under it, prefixes in Prefixes/). Proton is the nix-pinned GE-Proton
  # Steam and `play` use, linked into Heroic's tools folder so it shows up in the Wine version list.

  # Settings and store logins (GOG, Epic through legendaryConfig/), minus caches. Game installs
  # are re-downloadable; saves inside each prefix sit under the Wine user's profile (AppData,
  # Documents, Saved Games), re-included below gaming.wine's `Games/` exclude.
  den.aspects.gaming.heroic.backup = {
    home.include = [
      ".config/heroic/"
      "Games/Heroic/Prefixes/*/drive_c/users/"
    ];
    home.exclude = [
      ".config/heroic/images-cache/"
      ".config/heroic/store_cache/"
      ".config/heroic/tools/"
    ];
  };

  den.aspects.gaming.heroic.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.heroic ];
      xdg.configFile."heroic/tools/proton/GE-Proton-nix".source = pkgs.proton-ge-bin.steamcompattool;
    };
}
