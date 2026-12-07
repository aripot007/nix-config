{ den, lib, ... }:
# Cross-aspect data contracts. A quirk carries data; producers never name consumers, consumers
# only name the quirk. Pools are per entity: user-scope entries reach the host through the
# expose policies below. Pool order is unstable, so consumers merge order-insensitively.
let
  inherit (den.lib.policy) pipe;
in
{
  den.quirks.unfree.description = ''
    Unfree package names (lib.getName) the aspect needs. Consumed by den.aspects.system.unfree
    for both nixpkgs.config.allowUnfreePredicate (host) and the home's.
  '';

  den.policies.expose-unfree =
    { user, ... }:
    [ (pipe.from "unfree" [ pipe.expose ]) ];

  den.schema.user.includes = [ den.policies.expose-unfree ];
}
