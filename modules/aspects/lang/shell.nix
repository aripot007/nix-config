{
  # LazyVim has no shell extra: format sh with shfmt through conform.
  den.aspects.lang.shell = {
    nvim-plugins = [
      {
        name = "shfmt";
        lua = ''
          return {
            "stevearc/conform.nvim",
            opts = { formatters_by_ft = { sh = { "shfmt" } } },
          }
        '';
      }
    ];

    homeManager =
      { pkgs, ... }:
      {
        home.packages = [ pkgs.shfmt ];
      };
  };
}
