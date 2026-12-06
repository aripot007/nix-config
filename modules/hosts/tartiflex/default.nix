{
  inputs,
  den,
  ...
}:
{
  den.hosts.x86_64-linux.tartiflex.users.aristide = { };

  den.aspects.tartiflex = {
    includes = [ den.batteries.hostname ];

    nixos = { pkgs, ... }: {
      _module.args.inputs = inputs;

      imports = [
        inputs.disko.nixosModules.disko
        inputs.impermanence.nixosModules.impermanence
        inputs.nixos-hardware.nixosModules.framework-16-amd-ai-300-series
        inputs.sops-nix.nixosModules.sops
        inputs.musnix.nixosModules.musnix
        ./_nixos/rustic.nix
        ./_nixos/disko-config.nix
        ./_nixos/configuration.nix
        ./_nixos/impermanence.nix
        ./_nixos/secrets.nix
        ({ ... }: rec {
          users.groups = {
            backups = {
              name = "backups";
            };
          };

          users.users.aristide = {
            isNormalUser = true;
            extraGroups = [
              "wheel"
              "video"
              users.groups.backups.name
              "audio"
            ];
            packages = [ inputs.home-manager.packages."x86_64-linux".default ];
            initialHashedPassword = "$y$j9T$Lvd3ywzpKCyzP1mv/2DTH0$wOMAjMrBWDZUHXArA7061AwnYsPKcF0vzOD6ZPxu6kD";
            hashedPasswordFile = "/persist/secrets/passwords/aristide";
          };

          users.mutableUsers = false;

          hardware.inputmodule.enable = true;
        })
      ];

      environment.systemPackages = [ pkgs.hello ];
    };
  };
}
