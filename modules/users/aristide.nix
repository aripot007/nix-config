{ den, ... }:
{
  den.aspects.aristide = {
    includes = [
      den.batteries.define-user
      den.batteries.primary-user
      den.aspects.profiles.dev
    ];

    homeManager.programs.git.settings.user = {
      name = "aripot007";
      email = "32022176+aripot007@users.noreply.github.com";
    };
  };
}
