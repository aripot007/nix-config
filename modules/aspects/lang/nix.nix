{
  den.aspects.lang.nix = {
    lazyvim-extras = [ "lang.nix" ];

    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          nil
          nixfmt
        ];
      };
  };
}
