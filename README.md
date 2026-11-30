# nix-darwin

One flake for the whole Mac: system settings, Homebrew, packages, and dotfiles.

## New machine

Requires Apple Silicon. The hostname and the account name do not matter.

```sh
xcode-select --install
sh <(curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install)
```

Open a new terminal, then:

```sh
git clone https://github.com/LSleutsky/nix-darwin ~/.config/nix-darwin
sudo nix --extra-experimental-features "nix-command flakes" run nix-darwin/master#darwin-rebuild -- switch --impure --flake github:LSleutsky/nix-darwin#mac
```

## Updating

```sh
update-darwin
```

It updates every flake input, rebuilds, and on success commits and pushes `flake.lock`.
