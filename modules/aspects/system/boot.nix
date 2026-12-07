{
  # systemd-boot on EFI.
  den.aspects.system.boot.nixos.boot.loader = {
    systemd-boot.enable = true;
    systemd-boot.configurationLimit = 10;
    efi.canTouchEfiVariables = true;
  };
}
