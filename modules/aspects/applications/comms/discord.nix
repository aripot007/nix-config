{
  den.aspects.applications.comms.discord.unfree = [
    "discord"
    "discord-unwrapped"
  ];
  den.aspects.applications.comms.discord.homeManager =
    { pkgs, ... }:
    let
      # Discord 1.0.171 ships a new updater that ignores SKIP_MODULE_UPDATE, so it never finds the
      # store modules and quits with "Cannot find module 'discord_desktop_core'". Backport of
      # nixpkgs 6199c76f81 (#596428): disable the updater and point it at the store modules through
      # build_info.json. Drop once nixos-unstable carries that commit.
      unwrapped = pkgs.discord.unwrappedDiscord.overrideAttrs (old: {
        nativeBuildInputs = old.nativeBuildInputs ++ [ pkgs.jq ];
        postInstall = (old.postInstall or "") + ''
          for app in $out/opt/*/; do
            jq --arg root "''${app}modules" '. + { disableUpdater: true, localModulesRoot: $root }' \
              "$app/resources/build_info.json" > build_info.json
            install -m444 build_info.json "$app/resources/build_info.json"
          done
        '';
      });
    in
    {
      home.packages = [ (pkgs.discord.override { unwrappedDiscord = unwrapped; }) ];
    };
}
