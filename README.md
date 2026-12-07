# NixOS + home-manager config

Built on [den](https://den.denful.dev). See [CLAUDE.md](CLAUDE.md) for the layout and
[DEN.md](DEN.md) for den conventions.

## Daily use

The repo lives in `~/Projects/nix/config`; `/etc/nixos` and `~/.config/home-manager` link to it.

```sh
nixos-rebuild switch --sudo    # system
home-manager switch            # home (standalone)
nix flake check                # every host and home evaluates
nix fmt
```

## Installation (new host)

Format disks with the host's disko layout:

```sh
sudo nix --experimental-features "nix-command flakes" run github:nix-community/disko/latest -- \
  --mode destroy,format,mount ./modules/hosts/<host-name>/_nixos/disko-config.nix
```

Install NixOS:

```sh
sudo nixos-install --flake .#<host-name>
```

Then clone the repo to `~/Projects/nix/config` as the user, put the sops age key at
`/persist/secrets/sops-key.txt`, and run the first switches with an explicit
`--flake ~/Projects/nix/config` (the `/etc/nixos` and `~/.config/home-manager` links exist only
after them).
