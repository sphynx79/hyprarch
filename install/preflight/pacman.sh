#!/usr/bin/env bash
# shellcheck disable=SC2154
#|---/ /----+------------------------+------/ /|#
#|--/ /-----| Aur installation script|-----/ /-|#
#|-/ /------+------------------------+----/ /--|#

if [[ -z "$HYPRARCH_GLOBAL_LOADED" ]]; then
    scrDir=$(dirname "$(realpath "$0")")
    # shellcheck disable=SC1091
    if ! source "${scrDir}/install/global_fn.sh"; then
        echo "Error: unable to global_fn.sh..."
        exit 1
    fi
fi

if [ -f /etc/pacman.conf ] && [ ! -f /etc/pacman.conf.hyprarch.bkp ]; then
    print_log -sec "preflight" -stat "Adding extra spice to pacman configuration"
    if [ "${flg_DryRun}" -ne 1 ]; then
        # shellcheck disable=SC2154
        sudo cp /etc/pacman.conf /etc/pacman.conf.hyprarch.bkp
        sudo sed -i "/^#Color/c\Color\nILoveCandy" /etc/pacman.conf
        sudo sed -i "/^#VerbosePkgLists/c\VerbosePkgLists" /etc/pacman.conf
        sudo sed -i "/^#ParallelDownloads/c\ParallelDownloads = 5" /etc/pacman.conf
        sudo sed -i '/^#\[multilib\]/,+1 s/^#//' /etc/pacman.conf

        if gum spin --spinner pulse --title "🔄 Updating package database and system..." -- \
            sudo pacman -Syyu --noconfirm --needed ; then
            gum style --foreground 82 "✓ Successfully update database packages"
        else
            gum style --foreground 196 "✗ Failed update database packages"
        fi

        if gum spin --spinner pulse --title "Updating file database..." -- \
            sudo pacman -Fy; then
            gum style --foreground 82 "✓ Successfully update file database"
        else
            gum style --foreground 196 "✗ Failed to update file database"
        fi
    fi
fi
