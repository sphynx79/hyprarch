#!/usr/bin/env bash
# shellcheck disable=SC2154
#|---/ /--+---------------------------+-----/ /|#
#|--/ /---| Installa developmt script |----/ /-|#
#|-/ /---+----------------------------+---/ /--|#

# --------------------------------------------------- // Development
gum style --foreground "#3e9ce1" --bold --margin "1 0" "=== Development ==="
dev_packages=(
    llvm                                                  # collection of modular compiler tools
    clang                                                 # C language family frontend for LLVM"
)
install_with_dry_run "Development" "Install Development Packages" "${dev_packages[@]}"

# optional
if ! source "${scrDir}/install/config/development/optional.sh"; then
    echo "Error: unable to source development/optional.sh..."
    exit 1
fi

# TODO: #PRIORITY-4 Finire installazione dei tool extra di sviluppo
# if ! source "${scrDir}/install/config/development/nvim.sh"; then
#     echo "Error: unable to source nvim.sh..."
#     exit 1
# fi

# if ! source "${scrDir}/install/config/development/ruby.sh"; then
#     echo "Error: unable to source ruby.sh..."
#     exit 1
# fi

# if ! source "${scrDir}/install/config/development/docker.sh"; then
#     echo "Error: unable to source docker.sh..."
#     exit 1
# fi
