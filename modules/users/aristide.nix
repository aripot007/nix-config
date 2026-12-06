{ den, ... }: {
  den.aspects.aristide = {
    includes = [
      den.batteries.define-user
      den.batteries.primary-user
    ];
    homeManager = { pkgs, ... }: {
      home.packages = [
        pkgs.vim
        pkgs.cowsay
      ];
    };
  };
}
