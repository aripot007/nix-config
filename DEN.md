# den notes

Facts about [den](https://den.denful.dev) that bear on this repo. Upstream docs cover the rest:
clone `github:denful/den` and read `docs/src/content/docs/` offline rather than fetching pages
one at a time. Entries marked *(work repo)* were verified in a standalone-home-only config and
still need confirming against hosts here; drop the marker once confirmed.

Read this before adding or moving an aspect, declaring a host or home, or touching quirks or
host schema.

## Gotchas

- **Bare function under a nested key is a silent no-op** *(work repo)*.
  `den.aspects.lang.rust = { home, ... }: {...}` contributes nothing, with no warning. Write
  `den.aspects.lang.rust = { includes = [ fn ]; };` or a plain attrset whose class keys are
  functions.
- **Parametric args out of scope are silently inert.** `{ host, ... }` never fires on a
  standalone home without a declared host; `{ host, user }` fires only in user contexts.
- **`{ host }` functions in `den.default.includes` run once per user too** → "defined multiple
  times". Put host-only parametric aspects in `den.schema.host.includes`, or read `host` inside a
  class module (`nixos = { host, ... }: …`).
- **Group names must not collide with class names** *(work repo)*: `os`, `user`, `flake`, `apps`,
  `checks`, `packages`, `devShells`, `legacyPackages`, `wsl`, `hjem`, `maid`, `nixos`, `darwin`,
  `homeManager`.
- **`den.schema.aspect = den.lib.strict` breaks nested aspects** *(work repo)*. Strict mode only
  on entity kinds (`host`, `user`, `home`).
- **`den.schema` is freeform**: a misspelled kind (`den.schema.hots`) is accepted silently.
- **Reserved keys (`settings`) don't merge across files**: the last definition wins silently.
- **Host-pushed config never reaches a standalone `user@host` home.** Host policies,
  `den.aspects.<host>.provides.<user>` and `host-aspects` stop at the host user. Put per-machine
  home config on `den.aspects."aristide@<host>"`, which reaches both.
- **Quirk pools are per entity.** User-scope quirks reach the host only through a user-scope
  `pipe.expose` policy. Pool order is unstable: merge order-insensitively
  (`lib.unique (lib.flatten …)`).
- **Function-valued quirk entries get called with the context.** Wrap overlays and the like:
  `_: [ overlay ]`.
- **import-tree skips `_`-prefixed files and dirs.**
- **Flakes ignore untracked files.**

## Standing decisions

- **Standalone home-manager on NixOS hosts.** Host users have `classes = [ "user" ]`; the home is
  `den.homes.<system>."aristide@<host>"`, so aspects see the real `host` entity.
- **den tracks `github:denful/den/latest`** (releases only); the 0.20 user→host content split is
  acknowledged.
- **Hosts accept their users' NixOS content** (`den.schema.host.includes = [ den.batteries.user-aspects ]`,
  `modules/flake/defaults.nix`; verified). A feature chosen on the user side (`desktop.sway`,
  `gaming.steam`) keeps its `nixos` and `homeManager` halves in one aspect, included once on
  `aristide` or `aristide@<host>`. Host-only features (boot, network, GNOME) go in host
  profiles. Including one aspect on both sides would apply its `nixos` half twice.
- **Account settings go in the `user` class** (`den.aspects.aristide.user.extraGroups`); per-host
  ones (password file) on `den.aspects."aristide@<host>".user`.
- **Non-`.nix` files next to an aspect keep their real name** (`niri.kdl`, not `_niri.kdl`):
  import-tree only loads `.nix`, and a file's name becomes part of its store path.
- **Inputs are imported inside the aspect that uses them** (`nixos.imports = [ inputs.x.nixosModules.y ]`).
- **Per-host values are typed `den.schema.host` options** read as `host.<option>`, not freeform
  attributes, so typos fail evaluation.

## Deprecated, avoid

`den.provides` / `den._` (now `den.batteries`), `den.base` (now `den.schema`), `den.ctx` (now
`den.schema.<kind>.includes` + `den.policies`), `den.lib.parametric*`, `den.lib.take*`,
`den.lib.perHost/perUser/perHome`, `flake-aspects` input.
