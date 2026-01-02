#!/usr/bin/env bash
# shellcheck disable=SC2154
#|---/ /--+------------------------+-----/ /|#
#|--/ /---| Install desktop script |----/ /-|#
#|-/ /---+-------------------------+---/ /--|#

if [[ -z "$HYPRARCH_GLOBAL_LOADED" ]]; then
    scrDir=$(dirname "$(realpath "$0")")
    # shellcheck disable=SC1091
    if ! source "${scrDir}/install/global_fn.sh"; then
        echo "Error: unable to global_fn.sh..."
        exit 1
    fi
fi

# --------------------------------------------------- // Hyprland
gum style --foreground "#3e9ce1" --bold --margin "1 0" "=== Hyprland ==="
hyprland_packages=(
    hyprland                                               # wlroots-based wayland compositor
    hyprlock                                               # lock screen
    hyprpicker                                             # color picker
    hyprsunset                                             # blue light filter
    hypridle                                               # idle daemon
    xdg-desktop-portal-hyprland                            # xdg desktop portal for hyprland
    hyprland-qtutils                                       # hyprland-qtutils
)
install_with_dry_run "Desktop" "Install Hyprland packages" "${hyprland_packages[@]}"

# --------------------------------------------------- // Desktop Enviroment & Utility
gum style --foreground "#3e9ce1" --bold --margin "1 0" "=== Desktop Enviroment & Utility ==="
wm_packages=(
    dunst                                                  # notification daemon
    rofi-wayland                                           # application launcher
    waybar                                                 # system bar
    # swww                                                 # wallpaper
    # TODO: PRIORITY-2 #WALLPAPER Per osa uso swaybg [Omarchy] dopo sostituire con swww [Hyde]
    swaybg                                                 # wallpaper
    # TODO: PRIORITY-2 #NOTIFICHE Se uso Dunst vedere se swayos lo posso togliere
    swayosd
    wlogout                                                # logout menu
    grim                                                   # screenshot tool
    playerctl                                              # command-line controlling media player
    wireplumber                                            # policy manager implementation for PipeWire
    pamixer                                                # pulseaudio command-line mixer like amixer
    slurp                                                  # region select for screenshot/screenshare
    satty                                                  # modern Screenshot Annotation
    imv                                                    # image viewer for Wayland
    cliphist                                               # clipboard manager
    wl-clip-persist                                        # keep Wayland clipboard even after programs close (avoids crashes)
    polkit-gnome                                           # authentication agent
)
install_with_dry_run "Desktop" "Install Desktop Enviroment & Utility Packages" "${wm_packages[@]}"

# --------------------------------------------------- // Theming
gum style --foreground "#3e9ce1" --bold --margin "1 0" "=== Theming Packages ==="
theme_packages=(
    nwg-look                                               # gtk configuration tool
    qt5ct                                                  # qt5 configuration tool
    qt6ct                                                  # qt6 configuration tool
    kvantum                                                # svg based qt6 theme engine
    kvantum-qt5                                            # svg based qt5 theme engine
    qt5-wayland                                            # wayland support in qt5
    qt6-waylanordic-bluish-accent-theme                    # wayland support in qt6
    nordic-bluish-accent-theme                             # nord theme GTK
    kvantum-theme-nordic-git                               # nord theme QT
    papirus-icon-theme                                     # papirus icon
    papirus-folders                                        # papirus folder color

)
install_with_dry_run "Desktop" "Install Theming Packages" "${theme_packages[@]}"


# optional
if ! source "${scrDir}/install/config/desktop/optional.sh"; then
    print_log -r "Error: unable to source desktop/optional.sh..."
    exit 1
fi

