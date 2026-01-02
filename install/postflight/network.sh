#!/usr/bin/env bash
# shellcheck disable=SC2154
#|---/ /--+----------------------------------------+-----/ /|#
#|--/ /---| Setting network manager script         |----/ /-|#
#|-/ /---+-----------------------------------------+---/ /--|#

if [[ -z "$HYPRARCH_GLOBAL_LOADED" ]]; then
    scrDir=$(dirname "$(realpath "$0")")
    # shellcheck disable=SC1091
    if ! source "${scrDir}/install/global_fn.sh"; then
        echo "Error: unable to load global_fn.sh..."
        exit 1
    fi
fi

if gum confirm "Do you want install network manager setting?"; then
    # Install iwd explicitly if it wasn't included in archinstall
    # This can happen if archinstall used ethernet
    if ! command -v iwctl &>/dev/null; then
        if gum spin --spinner pulse --title "Install network manager packages..." -- \
           yay -S --noconfirm --needed iwd; then
            print_log -g "✓ Successfully install network manager packages"
            sudo systemctl enable --now iwd.service
        else
            print_log -r "✗ Failed install network manager packages"
        fi
    fi

    # Enable iwd.service only if it exists and non è già abilitato
    if systemctl list-unit-files --type=service | grep -q "^iwd.service"; then
        if ! systemctl is-enabled --quiet iwd.service; then
            sudo systemctl enable --now iwd.service
        fi
    else
          print_log -y "Servizio iwd.service non trovato, salto l'abilitazione"
    fi

    # Fix systemd-networkd-wait-online timeout for multiple interfaces
    # Wait for any interface to be online rather than all interfaces
    # https://wiki.archlinux.org/title/Systemd-networkd#Multiple_interfaces_that_are_not_connected_all_the_time

    override_dir=/etc/systemd/system/systemd-networkd-wait-online.service.d
    override_file=$override_dir/wait-for-only-one-interface.conf

    if [ ! -f "$override_file" ]; then
        sudo mkdir -p "$override_dir"
        sudo tee "$override_file" >/dev/null <<EOF
    [Service]
    ExecStart=
    ExecStart=/usr/lib/systemd/systemd-networkd-wait-online --any
    EOF
        sudo systemctl daemon-reload
    fi
else
    return 0
fi


