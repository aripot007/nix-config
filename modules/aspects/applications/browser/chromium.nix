{
  den.aspects.applications.browser.chromium = {
    homeManager.programs.chromium.enable = true;

    # Chromium keeps lots of trash in .config: only the profile and the global state.
    backup = {
      home.exclude = [ ".config/chromium/*" ];
      home.include = [
        ".config/chromium/Default" # profile
        ".config/chromium/Local State" # global settings, encryption key state
      ];
    };
  };
}
