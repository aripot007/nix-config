{
  # Strudel live coding: 100% local & offline static REPL (with built-in synths, Dirt-Samples,
  # and uzu-drumkit) plus strudel.nvim for Neovim integration via Chromium/Puppeteer.
  #
  # No always-running service:
  # - Standalone browser workflow: run `strudel` (starts local server on :4321, opens browser,
  #   stops server on Ctrl+C).
  # - Neovim workflow: open a `.str` or `.std` file and run `:StrudelLaunch` (starts
  #   `strudel-serve` on demand, launches Chromium synced to the buffer, and stops both on
  #   `:StrudelQuit` or Neovim exit).
  den.aspects.music.strudel = {
    # Chromium profile cache created by strudel.nvim's Puppeteer session.
    backup.home.exclude = [ ".cache/strudel-nvim/" ];

    homeManager =
      { pkgs, ... }:
      let
        strudelWeb = pkgs.callPackage ../../../pkgs/strudel-web.nix { };
        strudelNvim = pkgs.callPackage ../../../pkgs/strudel-nvim.nix { };

        strudel-serve = pkgs.writeShellApplication {
          name = "strudel-serve";
          text = ''
            port="''${1:-''${STRUDEL_PORT:-4321}}"
            exec ${pkgs.nodejs}/bin/node ${./strudel-serve.mjs} ${strudelWeb} "$port"
          '';
        };

        strudel = pkgs.writeShellApplication {
          name = "strudel";
          runtimeInputs = [
            strudel-serve
            pkgs.xdg-utils
          ];
          text = ''
            port="''${1:-''${STRUDEL_PORT:-4321}}"
            url="http://127.0.0.1:''${port}/"
            strudel-serve "$port" &
            server_pid=$!
            trap 'kill "$server_pid" 2>/dev/null || true' EXIT INT TERM
            sleep 0.3
            echo "Opening $url (press Ctrl+C to stop)"
            xdg-open "$url" >/dev/null 2>&1 || true
            wait "$server_pid"
          '';
        };
      in
      {
        home.packages = [
          strudel-serve
          strudel
        ];

        # Pre-built strudel.nvim (with puppeteer and URL patch) for the nvim-plugins quirk.
        xdg.dataFile."strudel.nvim".source = strudelNvim;
      };

    # strudel.nvim maps .str and .std files to the javascript filetype.
    nvim-treesitter-parsers = [ "javascript" ];

    nvim-plugins = [
      {
        name = "strudel";
        lua = ''
          return {
            dir = (vim.env.XDG_DATA_HOME or (vim.env.HOME .. "/.local/share")) .. "/strudel.nvim",
            event = {
              "BufReadPre *.str",
              "BufNewFile *.str",
              "BufReadPre *.std",
              "BufNewFile *.std",
            },
            cmd = {
              "StrudelLaunch",
              "StrudelQuit",
              "StrudelToggle",
              "StrudelUpdate",
              "StrudelStop",
              "StrudelSetBuffer",
              "StrudelExecute",
            },
            config = function()
              local strudel = require("strudel")
              local port = tonumber(vim.env.STRUDEL_PORT) or 4321
              local url = string.format("http://127.0.0.1:%d/", port)

              strudel.setup({
                browser_exec_path = vim.fn.exepath("chromium"),
                strudel_url = url,
                update_on_save = true,
                start_on_launch = true,
                report_eval_errors = true,
                sync_cursor = true,
              })

              -- Ensure filetype is set if lazy-loaded on BufNewFile/BufReadPre for the first buffer.
              local ext = vim.fn.expand("%:e")
              if ext == "str" or ext == "std" then
                vim.bo.filetype = "javascript"
              end

              local server_job = nil

              local function stop_server()
                if server_job then
                  local id = server_job
                  server_job = nil
                  vim.fn.jobstop(id)
                end
              end

              local function with_local_server(cb)
                if server_job and vim.fn.jobwait({ server_job }, 0)[1] == -1 then
                  cb()
                  return
                end

                local tcp = vim.uv.new_tcp()
                tcp:connect("127.0.0.1", port, function(err)
                  tcp:close()
                  if not err then
                    vim.schedule(function()
                      vim.notify("Using external Strudel server on :" .. port, vim.log.levels.INFO, { title = "Strudel" })
                      cb()
                    end)
                    return
                  end

                  vim.schedule(function()
                    local launched = false
                    server_job = vim.fn.jobstart({ "strudel-serve", tostring(port) }, {
                      stdout_buffered = false,
                      on_stdout = function(_, data)
                        if launched or not data then
                          return
                        end
                        for _, line in ipairs(data) do
                          if line:find("Strudel server listening on", 1, true) then
                            launched = true
                            vim.schedule(cb)
                            return
                          end
                        end
                      end,
                      on_exit = function(id, code)
                        if server_job == id then
                          server_job = nil
                          if code ~= 0 then
                            vim.schedule(function()
                              vim.notify("strudel-serve exited (" .. code .. ")", vim.log.levels.WARN, { title = "Strudel" })
                            end)
                          end
                        end
                      end,
                    })
                  end)
                end)
              end

              local function launch_all()
                with_local_server(function()
                  strudel.launch()
                end)
              end

              local function quit_all()
                if strudel.is_launched() then
                  strudel.quit()
                end
                stop_server()
              end

              vim.api.nvim_create_user_command("StrudelLaunch", launch_all, { desc = "Launch local Strudel server and browser" })
              vim.api.nvim_create_user_command("StrudelQuit", quit_all, { desc = "Quit Strudel browser and local server" })

              local group = vim.api.nvim_create_augroup("StrudelLocal", { clear = true })
              vim.api.nvim_create_autocmd("VimLeavePre", {
                group = group,
                callback = quit_all,
              })

              local function set_strudel_keymaps(buf)
                local map = function(mode, lhs, rhs, desc)
                  vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
                end
                map({ "n", "i" }, "<S-CR>", strudel.update, "Strudel update")
                map("n", "<localleader>l", launch_all, "Strudel launch")
                map("n", "<localleader>q", quit_all, "Strudel quit")
                map("n", "<localleader>t", strudel.toggle, "Strudel toggle play/stop")
                map("n", "<localleader>u", strudel.update, "Strudel update")
                map("n", "<localleader>s", strudel.stop, "Strudel stop")
                map("n", "<localleader>b", strudel.set_buffer, "Strudel set buffer")
                map("n", "<localleader>x", strudel.execute, "Strudel set buffer & update")
              end

              vim.api.nvim_create_autocmd({ "BufEnter", "BufWinEnter" }, {
                group = group,
                pattern = { "*.str", "*.std" },
                callback = function(ev)
                  set_strudel_keymaps(ev.buf)
                end,
              })

              if ext == "str" or ext == "std" then
                set_strudel_keymaps(0)
              end
            end,
          }
        '';
      }
    ];
  };
}
