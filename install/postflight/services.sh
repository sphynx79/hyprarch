#!/bin/bash
# shellcheck disable=SC2154
#|---/ /---+-----------------------+-----/ /|#
#|--/ /----| Service enable script |----/ /-|#
#|-/ /-----+---------------------------/ /--|#

gum style --foreground 226 --margin "1 0" "Enabling required services..."

services=(
    "NetworkManager"
    "bluetooth"
    "sddm"
)

for service in "${services[@]}"; do
    if [ "${flg_DryRun}" -eq 1 ]; then
        # Dry run - solo simulazione
        gum style --foreground 82 "  ✓ $service enabled"
    else
        # Esecuzione reale
        if [[ $service == "sddm" ]]; then
            cmd="sudo systemctl enable $service"
        else
            cmd="sudo systemctl enable --now $service"
        fi

        if eval "$cmd" 2>/dev/null; then
            gum style --foreground 82 "  ✓ $service enabled"
        else
            gum style --foreground 196 "  ✗ Failed to enable $service"
            exit 1
        fi
    fi
done
