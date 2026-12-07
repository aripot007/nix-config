{ den, ... }:
{
  # Home-manager is standalone, so a feature picked on the user side (sway, steam, …) can only
  # bring its system half if the host accepts its users' nixos content.
  den.schema.host.includes = [ den.batteries.user-aspects ];

  den.default.homeManager.programs.home-manager.enable = true;
}
