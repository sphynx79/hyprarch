#!/bin/bash
# shellcheck disable=SC2154
#|---/ /--+---------------------------+-----/ /|#
#|--/ /---| Theme installation script |----/ /-|#
#|-/ /----+---------------------------+---/ /--|#

# Prefer dark mode everything
print_log -sec "PostFlight" -stat "Setting GTK Theme && Icon"
if [ "${flg_DryRun}" -ne 1 ]; then
    gsettings set org.gnome.desktop.interface gtk-theme "Nordic-bluish-accent"
    gsettings set org.gnome.desktop.interface color-scheme "prefer-dark"
    gsettings set org.gnome.desktop.interface icon-theme "Papirus-Dark"
    # Set papirus color folder white
    papirus-folders -C white --theme Papirus-Dark
fi


# Setup theme links
print_log -sec "PostFlight" -stat "Setup theme link"
if [ "${flg_DryRun}" -ne 1 ]; then
    mkdir -p ~/.config/hyprarch/themes
    for f in ~/.local/share/hyprarch/themes/*; do ln -s "$f" ~/.config/hyprarch/themes/; done
fi

# Set initial theme
print_log -sec "PostFlight" -stat "Setup initial theme"
if [ "${flg_DryRun}" -ne 1 ]; then
    mkdir -p ~/.config/hyprarch/current
    ln -snf ~/.config/hyprarch/themes/nord ~/.config/hyprarch/current/theme
    ln -snf ~/.config/hyprarch/current/theme/backgrounds/1-nord.png ~/.config/hyprarch/current/background
    # Set specific app links for current theme
    # TODO: #PRIORITY-3 #NEOVIM Settare questa configurazione quando finito settare Neovim
    # ln -snf ~/.config/hyprarch/current/theme/neovim.lua ~/.config/nvim/lua/plugins/theme.lua

    mkdir -p ~/.config/btop/themes
    ln -snf ~/.config/hyprarch/current/theme/btop.theme ~/.config/btop/themes/current.theme

    # TODO: #PRIORITY-2 #NOTIFICHE vedere quale sistema notifiche usare
    # per ora uso mako [Omarchy] ma poi sostituisco con Dunst [Hyde]
    mkdir -p ~/.config/mako
    ln -snf ~/.config/hyprarch/current/theme/mako.ini ~/.config/mako/config
fi

