{ inputs, ... }:
{
  # DLC unlocker installer for Steam games.
  den.aspects.gaming.creamlinux.nixos =
    { pkgs, ... }:
    {
      environment.systemPackages = [ (import inputs.creamlinux-installer { inherit pkgs; }) ];
    };
}
