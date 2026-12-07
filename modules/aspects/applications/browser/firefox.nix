{
  # Settings, search engines and policies live in _firefox.nix.
  den.aspects.applications.browser.firefox = {
    homeManager.imports = [ ./_firefox.nix ];

    backup = {
      home.include = [ ".config/mozilla/firefox" ];
      home.exclude = [ ".config/mozilla/firefox/Crash Reports" ];
    };
  };
}
