{
  # TidalCycles live coding: Tidal (ghci) plus SuperDirt (sclang), edited with tidal.nvim.
  #
  # tidal-cycles-full packages SuperDirt with its Vowel and Dirt-Samples quarks in the store and
  # points sclang at them through its own sclang_conf.yaml, so nothing is installed into the home
  # (never run its `superdirt-install`, which would).
  #
  # `:TidalLaunch` in a .tidal buffer starts SuperDirt on demand via `superdirt-boot` (unless
  # UDP port 57120 is already bound externally) and stops it on `:TidalQuit` or Neovim exit, so no
  # audio daemon stays running in the background. `superdirt-boot` also works standalone.
  den.aspects.music.tidal = {
    homeManager =
      { pkgs, ... }:
      let
        tidal = pkgs.tidal-cycles-full;

        # The bare `superdirt-start` runs `SuperDirt.start;`, which often runs out of buffers
        # once Dirt-Samples is loaded. SuperDirt's own example startup raises the server limits.
        # Wrap with pw-jack so scsynth speaks JACK to PipeWire without global LD_LIBRARY_PATH.
        superdirt-boot = pkgs.writeShellApplication {
          name = "superdirt-boot";
          text = ''
            startup="''${1:-${tidal.superdirt}/quark/SuperDirt/superdirt_startup.scd}"
            exec ${pkgs.pipewire.jack}/bin/pw-jack ${tidal}/bin/superdirt-start "$startup"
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
            cmd = { "TidalLaunch", "Tidal", "TidalQuit", "TidalSuperDirtLog" },
            opts = {
              -- Keep the plugin's own BootTidal.hs: it wires up event highlighting.
              boot = { tidal = { cmd = "tidal-ghci" } },
              -- Defaults, except silence: <leader>d is LazyVim's debug group.
              mappings = {
                send_silence = { mode = "n", key = "<localleader>s" },
              },
            },
            config = function(_, opts)
              require("tidal").setup(opts)

              local superdirt_job = nil
              local superdirt_log = {}
              local max_log_lines = 500

              local function append_log(data)
                if not data then
                  return
                end
                for _, line in ipairs(data) do
                  if line ~= "" then
                    table.insert(superdirt_log, line)
                    if #superdirt_log > max_log_lines then
                      table.remove(superdirt_log, 1)
                    end
                    if line:find("SuperDirt: listening on port", 1, true) then
                      vim.schedule(function()
                        vim.notify("SuperDirt ready (UDP 57120)", vim.log.levels.INFO, { title = "Tidal" })
                      end)
                    end
                  end
                end
              end

              local function port_in_use(port)
                local udp = vim.uv.new_udp()
                if not udp then
                  return false
                end
                local ok = udp:bind("0.0.0.0", port)
                udp:close()
                return not ok
              end

              local function start_superdirt()
                if superdirt_job and vim.fn.jobwait({ superdirt_job }, 0)[1] == -1 then
                  return
                end
                if port_in_use(57120) then
                  vim.notify("Using external SuperDirt on UDP 57120", vim.log.levels.INFO, { title = "Tidal" })
                  return
                end
                superdirt_log = {}
                vim.notify("Starting SuperDirt...", vim.log.levels.INFO, { title = "Tidal" })
                superdirt_job = vim.fn.jobstart({ "superdirt-boot" }, {
                  stdout_buffered = false,
                  stderr_buffered = false,
                  on_stdout = function(_, data)
                    append_log(data)
                  end,
                  on_stderr = function(_, data)
                    append_log(data)
                  end,
                  on_exit = function(id, code)
                    if superdirt_job == id then
                      superdirt_job = nil
                      if code ~= 0 then
                        vim.schedule(function()
                          vim.notify(
                            "SuperDirt exited (" .. code .. "); see :TidalSuperDirtLog",
                            vim.log.levels.WARN,
                            { title = "Tidal" }
                          )
                        end)
                      end
                    end
                  end,
                })
              end

              local function stop_superdirt()
                if superdirt_job then
                  local id = superdirt_job
                  superdirt_job = nil
                  vim.fn.jobstop(id)
                end
              end

              local group = vim.api.nvim_create_augroup("TidalSuperDirt", { clear = true })
              vim.api.nvim_create_autocmd("User", {
                group = group,
                pattern = "TidalLaunch",
                callback = start_superdirt,
              })
              vim.api.nvim_create_autocmd("VimLeavePre", {
                group = group,
                callback = stop_superdirt,
              })

              vim.api.nvim_create_user_command("TidalQuit", function()
                require("tidal").api.exit_tidal()
                stop_superdirt()
              end, { desc = "Quit Tidal and SuperDirt" })

              vim.api.nvim_create_user_command("TidalSuperDirtLog", function()
                vim.cmd("botright split")
                local buf = vim.api.nvim_create_buf(false, true)
                vim.api.nvim_win_set_buf(0, buf)
                vim.bo[buf].buftype = "nofile"
                vim.bo[buf].bufhidden = "wipe"
                vim.bo[buf].swapfile = false
                vim.api.nvim_buf_set_lines(buf, 0, -1, false, superdirt_log)
                vim.bo[buf].modifiable = false
              end, { desc = "Show SuperDirt startup log" })
            end,
          }
        '';
      }
    ];
  };
}
