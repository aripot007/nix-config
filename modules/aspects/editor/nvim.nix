{ inputs, ... }:
{
  # LazyVim, built by lazyvim-nix (shared design with the work config).
  #
  # Core and extra LazyVim plugins come from the nix store in lazy.nvim's dev mode, and mason is
  # disabled, so every LSP and formatter must be a nix package -- hence installDependencies
  # below. Plugins outside LazyVim's set (fugitive, auto-save) are still cloned by lazy.nvim at
  # runtime.
  #
  # Language extras come from the lazyvim-extras quirk, so each lang aspect turns on its own
  # editor support and this file never names a language.
  den.aspects.editor.nvim = {
    # Plugins lazy.nvim clones at runtime.
    backup.home.exclude = [
      ".local/share/nvim/lazy/"
      ".local/share/nvim/mason/"
      ".local/share/nvim/site/"
    ];

    homeManager =
      {
        lazyvim-extras,
        nvim-plugins,
        nvim-treesitter-parsers,
        pkgs,
        lib,
        ...
      }:
      let
        # "lang.rust" -> { lang.rust = { enable = true; installDependencies = true; ... }; }
        #
        # runtime: whether lazyvim-nix should also install the language runtime. False for
        # anything a lang aspect already owns (lang.rust must not pull a second rustc).
        extraToAttrs =
          runtime: path:
          lib.setAttrByPath (lib.splitString "." path) {
            enable = true;
            installDependencies = true;
            installRuntimeDependencies = runtime;
          };

        # Not tied to any one language. These own their whole toolchain, runtime included.
        editorExtras = [
          "ai.claudecode"
          "coding.mini-surround"
          "coding.yanky"
          "editor.dial"
          "editor.inc-rename"
          "editor.mini-files"
          "lang.cmake"
          "lang.markdown"
          "lang.typst"
          "ui.treesitter-context"
          "util.mini-hipatterns"
        ];

        fromAspects = lib.unique (lib.flatten lazyvim-extras);
      in
      {
        imports = [ inputs.lazyvim.homeManagerModules.default ];

        programs.neovim = {
          defaultEditor = true;
          viAlias = true;
          vimAlias = true;
        };

        programs.lazyvim = {
          enable = true;

          extras = lib.mkMerge (map (extraToAttrs false) fromAspects ++ map (extraToAttrs true) editorExtras);

          # Gaps left by lazyvim-nix's (experimental) dependency installation for the enabled
          # extras, plus LazyVim core's Lua tooling, which no extra owns.
          extraPackages = with pkgs; [
            # LazyVim core
            lua-language-server
            stylua

            # not covered by their extras' installDependencies
            cmake-language-server # lang.cmake
            marksman # lang.markdown
            prettierd # lang.markdown formatting
            basedpyright # lang.python
            yaml-language-server # lang.yaml
          ];

          treesitterParsers = map (name: pkgs.vimPlugins.nvim-treesitter-parsers.${name}) (
            lib.unique (lib.flatten nvim-treesitter-parsers)
          );

          configFiles = ./lazyvim;

          plugins = lib.listToAttrs (
            map (spec: lib.nameValuePair spec.name spec.lua) (lib.flatten nvim-plugins)
          );
        };
      };
  };
}
