{ den, inputs, ... }:
{
  den.aspects.aristide = {
    includes = [
      den.batteries.define-user
      den.batteries.primary-user
      den.aspects.profiles.dev
      den.aspects.backup.home
    ];

    user = {
      extraGroups = [
        "wheel"
        "video"
        "backups"
        "audio"
      ];
      # Standalone home-manager: the CLI comes with the account.
      packages = [ inputs.home-manager.packages."x86_64-linux".default ];
    };

    homeManager.programs.tmux.enable = true;

    homeManager.programs.git.settings.user = {
      name = "aripot007";
      email = "32022176+aripot007@users.noreply.github.com";
    };
  };
}
