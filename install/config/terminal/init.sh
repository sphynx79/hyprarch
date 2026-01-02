#!/usr/bin/env bash
# shellcheck disable=SC2154
#|---/ /--+---------------------------+-----/ /|#
#|--/ /---| Installa terminal script |----/ /-|#
#|-/ /---+----------------------------+---/ /--|#

if [[ -z "$HYPRARCH_GLOBAL_LOADED" ]]; then
    scrDir=$(dirname "$(realpath "$0")")
    # shellcheck disable=SC1091
    if ! source "${scrDir}/install/global_fn.sh"; then
        echo "Error: unable to global_fn.sh..."
        exit 1
    fi
fi

# --------------------------------------------------- // Terminal
gum style --foreground "#3e9ce1" --bold --margin "1 0" "=== Terminal ==="
term_packages=(
    wget                                                  # network downloader tool
    curl                                                  # command line tool for transferring data
    unzip                                                 # archive extraction utility
    fd                                                    # simple, fast alternative to find
    jq                                                    # command-line JSON processor
    eza                                                   # modern replacement for ls with colors
    fzf                                                   # command-line fuzzy finder
    bat                                                   # cat clone with syntax highlighting
    man                                                   # manual pages for commands"
    less                                                  # file pager program
    ripgrep                                               # fast text search tool (rg)"
    wl-clipboard                                          # wayland clipboard utilities
    kitty                                                 # GPU-accelerated terminal emulator"
)
install_with_dry_run "Terminal tool" "Install Terminal Packages" "${term_packages[@]}"

# optional
if ! source "${scrDir}/install/config/terminal/optional.sh"; then
    print_log -r "Error: unable to source terminal/optional_dev.sh..."
    exit 1
fi
