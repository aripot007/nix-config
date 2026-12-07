{
  # NetworkManager with the openconnect VPN plugin and CLI.
  den.aspects.network.networkmanager.persist.directories = [
    "/etc/NetworkManager/system-connections"
  ];

  den.aspects.network.networkmanager.nixos =
    { pkgs, ... }:
    {
      networking.networkmanager = {
        enable = true;
        plugins = [ pkgs.networkmanager-openconnect ];
      };
      environment.systemPackages = [ pkgs.openconnect ];

      systemd.network.wait-online.enable = false;
      boot.initrd.systemd.network.wait-online.enable = false;
    };
}
