{
  den.aspects.network.vpn.persist.directories = [ "/var/lib/tailscale/" ];

  den.aspects.network.vpn.nixos =
    { config, pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.eddie ];
    };
}
