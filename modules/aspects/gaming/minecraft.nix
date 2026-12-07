{
  den.aspects.gaming.minecraft.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.prismlauncher ];
    };
}
