{ inputs, ... }: {
  imports = [ inputs.den.flakeModule ];

  systems = [ "x86_64-linux" ];

  # Adopt den 0.20's user→host content split now instead of at the 2027-01-01 deadline: a
  # user aspect's nixos content no longer reaches its host unless the host accepts it.
  den.migrations.user-host-content.acknowledged = true;
}
