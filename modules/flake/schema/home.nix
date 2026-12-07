{ den, ... }:
{
  # Typed per-home values (standalone homes), read in aspects as `home.<option>`.
  den.schema.home.isStrict = true;
  den.schema.home.imports = [
    (
      { lib, ... }:
      {
        options.stateVersion = lib.mkOption {
          type = lib.types.str;
          description = ''
            home.stateVersion: the home-manager release this home started with. Never bump it to
            follow upgrades. No default, so a new home must set it.
          '';
        };
      }
    )
  ];

  den.aspects.system.home-state-version.homeManager =
    { home, ... }:
    {
      home.stateVersion = home.stateVersion;
    };
  den.schema.home.includes = [ den.aspects.system.home-state-version ];
}
