My stock dev tools and settings loadout, organized via home-manager. Use as you see fit.

Installation:
-------------
```sh
# if Nix isn't installed:
sh <(curl -L https://nixos.org/nix/install)

git clone https://github.com/davehughes/dotfiles ~/.config/home-manager
cd ~/.config/home-manager

# Bootstrap using the Home Manager version pinned by this flake.
# On the Intel Mac (dsh-mbp), replace home-manager with home-manager-intel.
# Export so Home Manager's child Nix commands inherit these features too.
export NIX_CONFIG="${NIX_CONFIG:-}
extra-experimental-features = nix-command flakes"
nix run \
  --inputs-from . home-manager -- switch --flake .
```

The channel installer (`nix-shell '<home-manager>' -A install`) loads `home.nix`
directly, bypassing the flake that supplies its required `nixpkgs` argument.
If that installer already failed, run the bootstrap command above from this repo.

Layers:
-------
+ desktop -> [skhd](https://github.com/koekeishiya/skhd)
+ terminal -> [Ghostty](https://ghostty.org)
+ [tmux](https://github.com/tmux/tmux/wiki) + [nord theme](https://www.nordtheme.com/ports/tmux)
+ shell -> zsh + [Starship](https://starship.rs)-based prompt theme
+ editor (nvim)


Updating:
---------
```
nix flake update
hm switch --flake ~/.config/home-manager
```

Recovering:
-----------
Because OSX is horrendous dogshit, system upgrades love to overwrite essential sections of the system
default rc files, including the bits that we need for home-manager to work. (Re)add the following lines
to restore:
```
# Nix
if [ -e '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' ]; then
  . '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh'
fi
# End Nix
```

See [Codex configuration](codex/README.md) for shared defaults and local profiles.
