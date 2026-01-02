#!/usr/bin/env bash

ascii_art='
>>===================================================================<<
||                                                                   ||
||  _     _ __   __  _____   ______ _______  ______ _______ _     _  ||
||  |_____|   \_/   |_____] |_____/ |_____| |_____/ |       |_____|  ||
||  |     |    |    |       |    \_ |     | |    \_ |_____  |     |  ||
||                                                                   ||
>>===================================================================<<
'
# clear
# echo -e "\n$ascii_art\n"

# pacman -Q git &>/dev/null || sudo pacman -Sy --noconfirm --needed git

echo -e "\nCloning Hyprarch..."
# rm -rf ~/.local/share/hyprarch/
# git clone https://github.com/sphynx79/hyprarch.git ~/.local/share/hyprarch >/dev/null

# Use custom branch if instructed
# if [[ -n "$HYPRARCH_REF" ]]; then
#     echo -e "\eUsing branch: $HYPRARCH_REF"
#     cd ~/.local/share/hyprarch
#     git fetch origin "${HYPRARCH_REF}" && git checkout "${HYPRARCH_REF}"
#     cd -
# fi

echo -e "\nInstallation starting..."
# shellcheck disable=SC1091
source ~/.local/share/hyprarch/install.sh
