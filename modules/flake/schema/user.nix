{ den, ... }:
{
  # Host users: typos in den.hosts.<system>.<host>.users.<user> fail evaluation.
  den.schema.user.imports = [ den.lib.strict ];
}
