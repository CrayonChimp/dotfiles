# Dotfiles

Personal Linux configuration managed with GNU Stow.

## Packages
- kitty

- zsh
- bash
- vim
- nvim
- fastfetch
- yazi
- btop
- eza
- dprint

## Restore

Back up existing configuration files first.

Install GNU Stow, then run:

    cd ~/Documents/dotfiles
    stow -t "$HOME" kitty zsh bash vim nvim fastfetch yazi btop eza dprint

Review machine-specific paths and secrets before publishing.
