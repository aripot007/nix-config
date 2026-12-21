{
  # Windows games outside Steam, run with umu (Proton + the Steam Linux Runtime: DXVK, VKD3D-Proton,
  # protonfixes). `play` gives each game a folder under ~/Games holding its files, its prefix and
  # its env vars (see play.sh). Plain wine stays for one-off tools in ~/.wine.
  #
  # umu downloads the Steam Linux Runtime into ~/.local/share/umu on first run, then works
  # offline. Proton is the nix-pinned GE-Proton Steam uses, so umu never downloads one.

  # Games are re-downloadable and their saves are not worth the space.
  den.aspects.gaming.wine.backup = {
    home.exclude = [
      "Games/"
      ".wine/"
      ".local/share/umu/"
    ];
  };

  # For Japanese games and visual novels run with LANG=ja_JP.UTF-8 in their play.env.
  den.aspects.gaming.wine.nixos.i18n.extraLocales = [ "ja_JP.UTF-8/UTF-8" ];

  den.aspects.gaming.wine.homeManager =
    { pkgs, ... }:
    let
      proton = pkgs.proton-ge-bin.steamcompattool;
      play = pkgs.writeShellApplication {
        name = "play";
        runtimeInputs = [ pkgs.umu-launcher ];
        runtimeEnv.PROTONPATH = proton;
        text = builtins.readFile ./play.sh;
      };
    in
    {
      home.packages = [
        pkgs.wineWow64Packages.stable
        pkgs.umu-launcher
        play
      ];
      # Bare `umu-run` uses the same Proton as `play`.
      home.sessionVariables.PROTONPATH = "${proton}";
    };
}
