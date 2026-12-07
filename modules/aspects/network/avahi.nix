{
  # mDNS: .local names and printer discovery.
  den.aspects.network.avahi.nixos.services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };
}
