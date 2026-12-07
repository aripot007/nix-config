{ inputs, ... }:
{
  # Framework Laptop 16 (AMD Ryzen AI 300).
  den.aspects.tartiflex.nixos =
    { pkgs, ... }:
    {
      imports = [
        ./_nixos/hardware-configuration.nix
        inputs.nixos-hardware.nixosModules.framework-16-amd-ai-300-series
      ];

      # Latest kernel for wifi support.
      boot.kernelPackages = pkgs.linuxPackages_latest;

      # LED matrix / input modules.
      hardware.inputmodule.enable = true;
    };
}
