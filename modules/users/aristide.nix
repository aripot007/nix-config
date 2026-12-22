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

    # Managed bash: its profile sources hm-session-vars.sh, without which no home.sessionVariables
    # reach the session.
    homeManager.programs.bash.enable = true;
    # uv installs its tools here.
    homeManager.home.sessionPath = [ "$HOME/.local/bin" ];

    homeManager.programs.git.settings.user = {
      name = "aripot007";
      email = "32022176+aripot007@users.noreply.github.com";
    };
  };
}
