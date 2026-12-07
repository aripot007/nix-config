{ inputs, ... }:
{
  # Settings, search engines and policies live in _firefox.nix.
  den.aspects.applications.browser.firefox = {
    homeManager.imports = [ (import ./_firefox.nix inputs) ];

    backup = {
      home.include = [ ".config/mozilla/firefox" ];
      home.exclude = [ ".config/mozilla/firefox/Crash Reports" ];
    };
  };
}
