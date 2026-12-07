{
  # Home-wide backup rules, for every user aspect that includes it. App-specific rules live in
  # the app's aspect (chromium, firefox, steam, nvim, …).
  den.aspects.backup.home.backup = [
    {
      home.exclude = [
        ".cache/"
        ".npm"
        ".nix-defexpr"
        ".nix-profile"
        ".local/state"
        ".bash_history-*.tmp"
        ".local/share/flatpak"
        # .config is mostly home-manager output: keep only what is not
        ".config/*"
      ];
      home.include = [
        ".config/user-dirs.*" # xdg user dirs
        ".config/dconf"
        ".config/gtk-*/"
        ".config/mimeapps.list" # XDG mime application mapping
        ".config/monitors.xml"
        ".config/eddie" # AirVPN client
        ".config/tailscale"
      ];
    }
    {
      tier = "critical";
      home.include = [ "Documents" ];
    }
  ];
}
