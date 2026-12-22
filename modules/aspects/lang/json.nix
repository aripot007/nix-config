{
  # jsonls (vscode-langservers-extracted) comes from the extra's installDependencies and formats
  # through the LSP, comments included (jsonc). jq adds pretty/minify toggles for plain json.
  den.aspects.lang.json = {
    lazyvim-extras = [ "lang.json" ];

    nvim-plugins = [
      {
        name = "json-jq";
        lua = ''
          return {
            "stevearc/conform.nvim",
            opts = {
              formatters = {
                jq_minify = { command = "jq", args = { "-c", "." } },
              },
            },
            keys = {
              {
                "<localleader>p",
                function() require("conform").format({ formatters = { "jq" } }) end,
                ft = "json",
                desc = "Pretty-print JSON (jq)",
              },
              {
                "<localleader>m",
                function() require("conform").format({ formatters = { "jq_minify" } }) end,
                ft = "json",
                desc = "Minify JSON (jq)",
              },
            },
          }
        '';
      }
    ];

    homeManager =
      { pkgs, ... }:
      {
        home.packages = [ pkgs.jq ];
      };
  };
}
