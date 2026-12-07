{ inputs, ... }:
{
  # Settings, search engines and policies live in _firefox.nix.
  den.aspects.applications.browser.firefox.homeManager.imports = [ (import ./_firefox.nix inputs) ];
}
