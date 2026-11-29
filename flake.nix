{
  inputs = {
    import-tree.url = "github:denful/import-tree";
    den.url = "github:denful/den";

    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixos-hardware = {
      url = "github:NixOs/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    disko.url = "github:nix-community/disko/latest";
    disko.inputs.nixpkgs.follows = "nixpkgs";
    impermanence.url = "github:nix-community/impermanence";
    impermanence.inputs.home-manager.follows = "home-manager";
    niri.url = "github:sodiboo/niri-flake";
    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";
    creamlinux-installer = {
      type = "github";
      owner = "Novattz";
      repo = "creamlinux-installer";
      flake = false;
    };

    llm-agents.url = "github:numtide/llm-agents.nix";
    musnix = {
      url = "github:musnix/musnix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
  };
  outputs = inputs @ {
    self,
    nixos-hardware,
    disko,
    impermanence,
    nixpkgs,
    home-manager,
    creamlinux-installer,
    sops-nix,
    ...
  }: let
    den =
      (inputs.nixpkgs.lib.evalModules {
        modules = [(inputs.import-tree ./modules)];
        specialArgs.inputs = inputs;
      }).config;

    inherit (den.den.hosts.x86_64-linux) tartiflex;
  in {
    nixosConfigurations.tartiflex = nixpkgs.lib.nixosSystem {
      specialArgs = {inherit inputs;};

      modules = [
        disko.nixosModules.disko
        impermanence.nixosModules.impermanence
        nixos-hardware.nixosModules.framework-16-amd-ai-300-series
        sops-nix.nixosModules.sops
        inputs.musnix.nixosModules.musnix
        ./rustic.nix
        ./disko-config.nix
        ./configuration.nix
        ./impermanence.nix
        ./secrets.nix
        rec {
          users.groups = {
            backups = {name = "backups";};
          };

          users.users.aristide = {
            isNormalUser = true;
            extraGroups = ["wheel" "video" users.groups.backups.name "audio"];
            packages = [inputs.home-manager.packages."x86_64-linux".default];
            initialHashedPassword = "$y$j9T$Lvd3ywzpKCyzP1mv/2DTH0$wOMAjMrBWDZUHXArA7061AwnYsPKcF0vzOD6ZPxu6kD";
            hashedPasswordFile = "/persist/secrets/passwords/aristide";
          };

          users.mutableUsers = false;

          hardware.inputmodule.enable = true;
        }

        tartiflex.mainModule
      ];
    };

    homeConfigurations = {
      "aristide@tartiflex" = home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.x86_64-linux;
        extraSpecialArgs = {inherit inputs;};
        modules = [
          ./home.nix
          ./git.nix
          ./firefox.nix
          ./niri.nix
          ./opencode.nix
          den.den.homes.x86_64-linux."aristide@tartiflex".mainModule
        ];
      };
    };
  };
}
