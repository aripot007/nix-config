{
  # Neovim with a LazyVim config kept outside the store (nvim/ at the repo root), so lazy.nvim
  # can write its lockfile. Mason is disabled there; LSPs and formatters come from extraPackages.
  # Plugin and tool downloads, re-fetched by lazy.nvim.
  den.aspects.editor.nvim.backup.home.exclude = [
    ".local/share/nvim/lazy/"
    ".local/share/nvim/mason/"
    ".local/share/nvim/site/"
  ];

  den.aspects.editor.nvim.homeManager =
    { config, pkgs, ... }:
    {
      programs.neovim = {
        enable = true;
        defaultEditor = true;
        viAlias = true;
        vimAlias = true;

        # Prevent home-manager from trying to write in the out-of-store config files
        sideloadInitLua = true;

        extraPackages = with pkgs; [
          ripgrep
          fd
          gcc
          gnumake
          tree-sitter
          lua-language-server
          yaml-language-server
          nil
          alejandra
          stylua
          shfmt
        ];
      };

      xdg.configFile."nvim".source =
        config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/nixos/nvim";
    };
}
