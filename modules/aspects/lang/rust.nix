{
  den.aspects.lang.rust.homeManager =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        cargo
        rustc
      ];
    };
}
