#!/bin/bash
# shellcheck disable=SC2154
#|---/ /--+----------------------------+-----/ /|#
#|--/ /---|     Git config file        |----/ /-|#
#|-/ /---+-----------------------------+---/ /--|#

if gum confirm "Do you want git config?"; then
    # Configure identification
    echo -e "\nEnter identification for git and autocomplete..."
    HYPRARCH_USER_NAME=$(gum input --placeholder "Enter full name" --prompt "Name> ")
    HYPRARCH_USER_EMAIL=$(gum input --placeholder "Enter email address" --prompt "Email> ")
    # Set common git aliases
    git config --global alias.co checkout
    git config --global alias.br branch
    git config --global alias.ci commit
    git config --global alias.st status
    git config --global pull.rebase true
    git config --global init.defaultBranch master

    # Set identification from install inputs
    if [[ -n "${HYPRARCH_USER_NAME//[[:space:]]/}" ]]; then
      git config --global user.name "$HYPRARCH_USER_NAME"
    fi

    if [[ -n "${HYPRARCH_USER_EMAIL//[[:space:]]/}" ]]; then
      git config --global user.email "$HYPRARCH_USER_EMAIL"
    fi

    # Set default XCompose that is triggered with CapsLock
    tee ~/.XCompose >/dev/null <<EOF
    include "%H/.local/share/hyprarch/default/xcompose"

    # Identification
    <Multi_key> <space> <n> : "$HYPRARCH_USER_NAME"
    <Multi_key> <space> <e> : "$HYPRARCH_USER_EMAIL"
    EOF
else
    return 0
fi
