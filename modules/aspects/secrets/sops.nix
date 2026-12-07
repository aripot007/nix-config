{ inputs, ... }:
{
  # sops-nix, decrypting with the host's age key kept on the persistent subvolume (read
  # directly, not through an impermanence bind mount, so it is there before activation).
  # The host sets sops.defaultSopsFile to its secrets/hosts/<host>.yaml.
  den.aspects.secrets.sops.backup = {
    tier = "critical";
    include = [ "/persist/secrets" ];
  };

  den.aspects.secrets.sops.nixos = {
    imports = [ inputs.sops-nix.nixosModules.sops ];
    sops.age.keyFile = "/persist/secrets/sops-key.txt";
  };
}
