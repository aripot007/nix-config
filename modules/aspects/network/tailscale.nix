{
  den.aspects.network.tailscale.persist.directories = [ "/var/lib/tailscale/" ];

  den.aspects.network.tailscale.nixos =
    { config, ... }:
    {
      services.tailscale.enable = true;

      networking.firewall = {
        # Always allow traffic from the tailnet
        trustedInterfaces = [ config.services.tailscale.interfaceName ];
        allowedUDPPorts = [ config.services.tailscale.port ];
      };

      # Force tailscaled to use nftables (critical for clean nftables-only systems): avoids the
      # iptables-compat translation layer issues.
      systemd.services.tailscaled.serviceConfig.Environment = [
        "TS_DEBUG_FIREWALL_MODE=nftables"
      ];
    };
}
