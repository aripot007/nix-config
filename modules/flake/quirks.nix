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

  den.quirks.persist.description = ''
    System paths to keep across reboots on an impermanent host:
    { directories ? [ ]; files ? [ ]; store ? "state"; }, entries as accepted by
    environment.persistence. `store` picks the persistent filesystem (see storage.impermanence:
    "state" → /persist, "logs" → /logs). Consumed by den.aspects.storage.impermanence; ignored
    on hosts without it.
  '';

  den.quirks.persistHome.description = ''
    Home paths (relative to the home directory) to keep across reboots, same shape as
    `persist`. Declared for hosts with an ephemeral home; no consumer yet.
  '';

  den.policies.expose-unfree =
    { user, ... }:
    [ (pipe.from "unfree" [ pipe.expose ]) ];

  den.policies.expose-persist =
    { user, ... }:
    [ (pipe.from "persist" [ pipe.expose ]) ];

  den.schema.user.includes = [
    den.policies.expose-unfree
    den.policies.expose-persist
  ];
}
