{
  # Rescue kit available to root on every host.
  den.aspects.system.packages.nixos =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        vim
        wget
        git
      ];
    };
}
