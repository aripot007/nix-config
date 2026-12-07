{
  den.aspects.lang.rust.lazyvim-extras = [ "lang.rust" ];
  den.aspects.lang.rust.homeManager =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        cargo
        rustc
      ];
    };
}
