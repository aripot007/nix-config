{ den, ... }:
{
  den.homes.x86_64-linux."aristide@tartiflex" = { };

  # aristide on tartiflex: reaches both the host user and the standalone home.
  den.aspects."aristide@tartiflex" = {
    includes = [ den.aspects.profiles.desktop-home ];

    user = {
      initialHashedPassword = "$y$j9T$Lvd3ywzpKCyzP1mv/2DTH0$wOMAjMrBWDZUHXArA7061AwnYsPKcF0vzOD6ZPxu6kD";
      hashedPasswordFile = "/persist/secrets/passwords/aristide";
    };

    homeManager =
      { pkgs, ... }:
      {
        home.stateVersion = "26.05";

        programs.home-manager.enable = true;

        # Unknown purpose, carried over as-is: see TODO.md.
        home.packages = [ pkgs.libX11.dev ];
      };
  };
}
