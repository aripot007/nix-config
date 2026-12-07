{ inputs, ... }:
{
  # Realtime audio tuning for music production.
  den.aspects.audio.musnix.nixos = {
    imports = [ inputs.musnix.nixosModules.musnix ];
    musnix.enable = true;
  };
}
