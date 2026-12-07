{
  # TidalCycles live coding: Tidal (ghci) plus SuperDirt (sclang), edited with tidal.nvim.
  #
  # tidal-cycles-full packages SuperDirt with its Vowel and Dirt-Samples quarks in the store and
  # points sclang at them through its own sclang_conf.yaml, so nothing is installed into the home
  # (never run its `superdirt-install`, which would). Start the audio side by hand with
  # `superdirt-boot`, then `:TidalLaunch` in a .tidal buffer.
  den.aspects.music.tidal = {
    # scsynth speaks JACK; PipeWire provides it.
    nixos.services.pipewire.jack.enable = true;

    homeManager =
      { pkgs, ... }:
      let
        tidal = pkgs.tidal-cycles-full;

        # The bare `superdirt-start` runs `SuperDirt.start;`, which often runs out of buffers
        # once Dirt-Samples is loaded. SuperDirt's own example startup raises the server limits.
        superdirt-boot = pkgs.writeShellApplication {
          name = "superdirt-boot";
          text = ''
            exec ${tidal}/bin/superdirt-start ${tidal.superdirt}/quark/SuperDirt/superdirt_startup.scd
          '';
        };

        # ghci with the tidal library, for tidal.nvim (its Lua spec cannot reach store paths).
        tidal-ghci = pkgs.writeShellApplication {
          name = "tidal-ghci";
          text = ''
            exec ${tidal.ghcWithTidal}/bin/ghci "$@"
          '';
        };
      in
      {
        home.packages = [
          tidal
          superdirt-boot
          tidal-ghci
        ];
      };

    # send_node needs the haskell parser; tidal.nvim maps the tidal filetype onto it.
    nvim-treesitter-parsers = [ "haskell" ];

    nvim-plugins = [
      {
        name = "tidal";
        lua = ''
          return {
            url = "https://codeberg.org/MrReason/tidal.nvim",
            -- The plugin registers the .tidal filetype when loaded, so load it before the
            -- buffer's filetype is detected.
            event = { "BufReadPre *.tidal", "BufNewFile *.tidal" },
            opts = {
              -- Keep the plugin's own BootTidal.hs: it wires up event highlighting.
              boot = { tidal = { cmd = "tidal-ghci" } },
              -- Defaults, except silence: <leader>d is LazyVim's debug group.
              mappings = {
                send_silence = { mode = "n", key = "<localleader>s" },
              },
            },
          }
        '';
      }
    ];
  };
}
