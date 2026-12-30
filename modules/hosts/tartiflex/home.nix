{ den, ... }:
{
  den.homes.x86_64-linux."aristide@tartiflex".stateVersion = "26.05";

  # aristide on tartiflex: reaches both the host user and the standalone home.
  den.aspects."aristide@tartiflex" = {
    includes = [
      den.aspects.profiles.desktop-home
      den.aspects.profiles.music
      den.aspects.dev.reverse-engineering
      den.aspects.ai.llama-server
    ];

    user = {
      initialHashedPassword = "$y$j9T$Lvd3ywzpKCyzP1mv/2DTH0$wOMAjMrBWDZUHXArA7061AwnYsPKcF0vzOD6ZPxu6kD";
      hashedPasswordFile = "/persist/secrets/passwords/aristide";
    };

    homeManager =
      { pkgs, ... }:
      {
        programs.home-manager.enable = true;

        # llama-server on the RX 7700S (Vulkan1 is the 860M iGPU).
        systemd.user.services."llama-server@".Service.Environment = [ "LLAMA_ARG_DEVICE=Vulkan0" ];

        # Unknown purpose, carried over as-is: see TODO.md.
        home.packages = [ pkgs.libX11.dev ];
      };
  };
}
