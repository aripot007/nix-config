{
  den.aspects.gaming.steam.unfree = [
    "steam"
    "steam-unwrapped"
  ];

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
