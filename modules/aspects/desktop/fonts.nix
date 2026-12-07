{
  den.aspects.desktop.fonts.nixos =
    { pkgs, ... }:
    {
      fonts = {
        enableDefaultPackages = true;
        fontconfig = {
          antialias = true;
          hinting.enable = true;
          hinting.autohint = true;
        };
        packages = with pkgs; [
          nerd-fonts.symbols-only
          nerd-fonts.jetbrains-mono
        ];
      };
    };
}
