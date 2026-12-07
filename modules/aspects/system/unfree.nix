{ den, ... }:
let
  predicate =
    { lib, unfree, ... }:
    {
      nixpkgs.config.allowUnfreePredicate =
        pkg: builtins.elem (lib.getName pkg) (lib.unique (lib.flatten unfree));
    };
in
{
  # Allow exactly the unfree packages that included aspects declare via the `unfree` quirk.
  den.aspects.system.unfree = {
    nixos = predicate;
    homeManager = predicate;
  };

  # Kind-level includes, so the nixos half never also arrives through a user scope.
  den.schema.host.includes = [ den.aspects.system.unfree ];
  den.schema.home.includes = [ den.aspects.system.unfree ];
}
