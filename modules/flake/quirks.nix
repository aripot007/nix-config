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

  den.quirks.lazyvim-extras.description = ''
    LazyVim extras to enable, as dotted paths into programs.lazyvim.extras (e.g. "lang.rust"),
    matching upstream LazyVim's spelling. Lets each lang aspect turn on its own editor support.
    Consumed by den.aspects.editor.nvim.
  '';

  den.quirks.nvim-plugins.description = ''
    Raw LazyVim plugin specs, as { name; lua; }. Each becomes lua/plugins/<name>.lua. For
    plugins with no LazyVim extra; prefer lazyvim-extras when one exists. Consumed by
    den.aspects.editor.nvim.
  '';

  den.quirks.nvim-treesitter-parsers.description = ''
    Treesitter parser names (attributes of pkgs.vimPlugins.nvim-treesitter-parsers) to install
    beyond what the enabled LazyVim extras bring. Consumed by den.aspects.editor.nvim.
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

  den.quirks.backup.description = ''
    Paths to back up or leave out:
    { include ? [ ]; exclude ? [ ]; home ? { include ? [ ]; exclude ? [ ]; }; tier ? "standard"; }.
    include/exclude are absolute; home.* are relative to the user's home and only valid on
    user-side aspects (the expose policy stamps the user). Entries may use rustic glob
    wildcards. Tiers: "critical", "standard" (retention in backup.rustic). Consumed by
    den.aspects.backup.rustic.
  '';

  den.policies.expose-backup =
    { user, ... }:
    [
      (pipe.from "backup" [
        (pipe.transform (e: e // { user = user.userName; }))
        pipe.expose
      ])
    ];

  den.policies.expose-unfree =
    { user, ... }:
    [ (pipe.from "unfree" [ pipe.expose ]) ];

  den.policies.expose-persist =
    { user, ... }:
    [ (pipe.from "persist" [ pipe.expose ]) ];

  den.schema.user.includes = [
    den.policies.expose-unfree
    den.policies.expose-persist
    den.policies.expose-backup
  ];
}
