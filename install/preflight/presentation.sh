#!/usr/bin/env bash
# shellcheck disable=SC2154
#|---/ /----+---------------------------------+------/ /|#
#|--/ /-----| Presentation installation script|-----/ /-|#
#|-/ /------+---------------------------------+----/ /--|#

if [[ -z "$HYPRARCH_GLOBAL_LOADED" ]]; then
    scrDir=$(dirname "$(realpath "$0")")
    # shellcheck disable=SC1091
    if ! source "${scrDir}/install/global_fn.sh"; then
        echo "Error: unable to global_fn.sh..."
        exit 1
    fi
fi

print_log -sec "preflight" -stat "Installing presentation packages"
if [ "${flg_DryRun}" -ne 1 ]; then
    gum style --foreground 226 "Installing: python-terminaltexteffects"
    if gum spin --spinner pulse --title "Installing packages." -- \
        yay -S --noconfirm --needed "python-terminaltexteffects"; then
        gum style --foreground 82 "✓ Successfully installed"
    else
        gum style --foreground 196 "✗ Failed to install some packages"
    fi
    # if yay -S --noconfirm --needed python-terminaltexteffects >/dev/null 2>&1; then
    #     print_log -g "[presentation]" -b " :: " "Successfully installa presentation packages"
    # else
    #     print_log -r "[error]" -b " :: " "Failed install presentation packages"
    # fi
fi

