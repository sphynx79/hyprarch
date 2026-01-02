#!/usr/bin/env bash
# shellcheck disable=SC2154
#|---/ /--+-----------------------+-----/ /|#
#|--/ /---| Install System script |----/ /-|#
#|-/ /---+------------------------+---/ /--|#

if [[ -z "$HYPRARCH_GLOBAL_LOADED" ]]; then
    scrDir=$(dirname "$(realpath "$0")")
    # shellcheck disable=SC1091
    if ! source "${scrDir}/install/global_fn.sh"; then
        echo "Error: unable to global_fn.sh..."
        exit 1
    fi
fi

# --------------------------------------------------- // Dependencies
gum style --foreground "#3e9ce1" --bold --margin "1 0" "=== Dependencies ==="
dep_packages=(
    xdg-desktop-portal-gtk                                 # file picker and dbus  integration
    xdg-user-dirs                                          # Manage user directories like ~/Desktop and ~/Music
    pacman-contrib                                         # for system update check
    parallel                                               # for parallel processing
    qt5-imageformats                                       # for dolphin image thumbnails
    ffmpegthumbs                                           # for dolphin video thumbnails
    kde-cli-tools                                          # for dolphin file type defaults
    libnotify                                              # for notifications
    noto-fonts-emoji                                       # emoji font
)
install_with_dry_run "Core" "Install Dependencies" "${dep_packages[@]}"

# --------------------------------------------------- // System
gum style --foreground "#3e9ce1" --bold --margin "1 0" "=== System Packages ==="
system_packages=(
    pipewire                                               # audio/video server
    pipewire-alsa                                          # pipewire alsa client
    pipewire-audio                                         # pipewire audio client
    pipewire-jack                                          # pipewire jack client
    pipewire-pulse                                         # pipewire pulseaudio client
    gst-plugin-pipewire                                    # pipewire gstreamer client
    wireplumber                                            # pipewire session manager
    pavucontrol                                            # pulseaudio volume control
    pamixer                                                # pulseaudio cli mixer
    networkmanager                                         # network manager
    network-manager-applet                                 # network manager system tray utility
    bluez                                                  # bluetooth protocol stack
    bluez-utils                                            # bluetooth utility cli
    blueman                                                # bluetooth manager gui
    brightnessctl                                          # screen brightness control
    playerctl                                              # media controls
    udiskie                                                # manage removable media
    uwsm                                                   # wayland session management via systemd
)
install_with_dry_run "Core" "Install System Packages" "${system_packages[@]}"

# --------------------------------------------------- // Display Manager
gum style --foreground "#3e9ce1" --bold --margin "1 0" "=== Display Manager ==="
dm_packages=(
    sddm                                                   # display manager for KDE plasma
    qt5-quickcontrols                                      # for sddm theme ui elements
    qt5-quickcontrols2                                     # for sddm theme ui elements
    qt5-graphicaleffects                                   # for sddm theme effects
)
install_with_dry_run "Core" "Install Display Manager" "${dm_packages[@]}"
