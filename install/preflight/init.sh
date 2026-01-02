#!/usr/bin/env bash
# shellcheck disable=SC2154
#|---/ /+--------------------------+--------/ /|#
#|--/ /-| Preflight installation script |--/ /-|#
#|-/ /---+-------------------------+------/ /--|#

if [[ -z "$HYPRARCH_GLOBAL_LOADED" ]]; then
    scrDir=$(dirname "$(realpath "$0")")
    # shellcheck disable=SC1091
    if ! source "${scrDir}/install/global_fn.sh"; then
        echo "Error: unable to global_fn.sh..."
        exit 1
    fi
fi

if ! command -v gum &> /dev/null; then
    print_log -sec "preflight" -stat "Gum not found installing"
    if [ "${flg_DryRun}" -ne 1 ]; then
        if sudo pacman -S --noconfirm --needed gum > /dev/null 2>&1; then
            echo -e "\e[32mGum installed successfully\e[0m"
        else
            echo -e "\e[31mFailed to install gum\e[0m"
            return 1
        fi
    fi
fi

if ! source "${scrDir}/install/preflight/pacman.sh"; then
    echo "Error: unable to source pacman.sh..."
    exit 1
fi

if ! source "${scrDir}/install/preflight/aur.sh"; then
    echo "Error: unable to source aur.sh..."
    exit 1
fi

if ! source "${scrDir}/install/preflight/presentation.sh"; then
    echo "Error: unable to source aur.sh..."
    exit 1
fi
