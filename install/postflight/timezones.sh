#!/usr/bin/env bash
# shellcheck disable=SC2154
#|---/ /--+-------------------------+-----/ /|#
#|--/ /---| Timezone install script |----/ /-|#
#|-/ /---+--------------------------+---/ /--|#

if gum confirm "Do you want install timezone service?"; then
    if ! command -v tzupdate &>/dev/null; then
      yay -S --noconfirm --needed tzupdate
      sudo tee /etc/sudoers.d/hyprarch-tzupdate >/dev/null <<EOF
    %wheel ALL=(root) NOPASSWD: /usr/bin/tzupdate, /usr/bin/timedatectl
EOF
      sudo chmod 0440 /etc/sudoers.d/hyprarch-tzupdate
    fi
else
    return 0
fi
