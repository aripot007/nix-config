{ den, ... }:
{
  # Values shared by hosts, users and homes, read as `host.<option>` / `home.<option>`.
  den.schema.conf.imports = [
    (
      { lib, ... }:
      {
        options.flakePath = lib.mkOption {
          type = lib.types.str;
          default = "/home/aristide/Projects/nix/config";
          description = ''
            Where this repo is checked out on the machine (user-owned, edited without root).
            /etc/nixos and ~/.config/home-manager link here, so `nixos-rebuild switch --sudo` and
            `home-manager switch` need no --flake.
          '';
        };
      }
    )
  ];

  # /etc/nixos → the checkout. nixos-rebuild evaluates as the invoking user and only escalates
  # to activate, so root never reads the user-owned git repo.
  den.aspects.system.flake-path.nixos =
    { host, ... }:
    {
      environment.etc."nixos".source = host.flakePath;
    };
  den.schema.host.includes = [ den.aspects.system.flake-path ];

  # ~/.config/home-manager → the checkout; home-manager then finds "$USER@$(hostname)".
  den.aspects.system.home-flake-path.homeManager =
    { config, home, ... }:
    {
      xdg.configFile."home-manager".source = config.lib.file.mkOutOfStoreSymlink home.flakePath;
    };
  den.schema.home.includes = [ den.aspects.system.home-flake-path ];
}
