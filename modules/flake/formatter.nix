{
  perSystem = { pkgs, ... }: {
    # `nix fmt` formats every .nix file in the repo with nixfmt.
    formatter = pkgs.nixfmt-tree;
  };
}
