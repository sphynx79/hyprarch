#!/bin/bash
# shellcheck disable=SC2154
#|---/ /---+-------------------------------+-----/ /|#
#|--/ /----| Terminal apps optional script |----/ /-|#
#|-/ /-----+-------------------------------+---/ /--|#

if [[ -z "$HYPRARCH_GLOBAL_LOADED" ]]; then
    scrDir=$(dirname "$(realpath "$0")")
    # shellcheck disable=SC1091
    if ! source "${scrDir}/install/global_fn.sh"; then
        echo "Error: unable to global_fn.sh..."
        exit 1
    fi
fi

# --------------------------------------------------- // Terminal package optional
gum style --foreground "#3e9ce1" --bold --margin "1 0" "=== Terminal (Optional) ==="

# Define available terminal applications with their descriptions
declare -A terminal_descriptions=(
    ["fastfetch"]="System information tool"
    ["btop"]="Resource monitor with better interface"
    ["whois"]="Domain and IP lookup tool"
    ["plocate"]="Fast file locating tool"
    ["zoxide"]="Smart cd command with fuzzy matching"
    ["tealdeer"]="Fast tldr implementation in Rust"
    ["alacritty"]="GPU-accelerated terminal emulator"
)

# Define preselected applications (these will appear first and be pre-checked)
preselected_terminal=("fastfetch" "btop" "plocate")

# Create ordered list: preselected first, then others
ordered_terminal_options=()
remaining_terminal=()

# Add preselected applications first
for app in "${preselected_terminal[@]}"; do
    if [[ -n "${terminal_descriptions[$app]}" ]]; then
        ordered_terminal_options+=("$app - ${terminal_descriptions[$app]}")
    fi
done

# Add remaining applications
for app in "${!terminal_descriptions[@]}"; do
    # Check if app is not in preselected
    if [[ ! " ${preselected_terminal[*]} " =~ " ${app} " ]]; then
        remaining_terminal+=("$app - ${terminal_descriptions[$app]}")
    fi
done

# Add remaining apps to ordered list
ordered_terminal_options+=("${remaining_terminal[@]}")

# Show checkbox for selecting terminal applications
gum style --foreground 212 --bold "Select terminal applications to install:"
echo

# Capture both output and exit code of gum choose
set +e  # Temporarily disable exit on error
selected_terminal=$(gum choose --no-limit --height=20 \
    --selected "fastfetch - ${terminal_descriptions[fastfetch]}" \
    --selected "btop - ${terminal_descriptions[btop]}" \
    --selected "plocate - ${terminal_descriptions[plocate]}" \
    "${ordered_terminal_options[@]}")

gum_exit_code=$?
set -e  # Re-enable exit on error

# Check if gum was interrupted (Ctrl+C usually returns exit code 130 or 1)
if [[ $gum_exit_code -eq 130 ]] || [[ $gum_exit_code -eq 1 && -z "$selected_terminal" ]]; then
    # User pressed Ctrl+C during gum choose
    catch_interrupt
fi

# Check if any applications were selected
if [[ -n "$selected_terminal" ]]; then
    # Extract only package names from selections
    terminal_optional_packages=()
    while IFS= read -r line; do
        # Extract package name (before " - ")
        package_name=$(echo "$line" | cut -d' ' -f1)
        terminal_optional_packages+=("$package_name")
    done <<< "$selected_terminal"

    gum style --foreground 82 "Selected terminal applications: ${terminal_optional_packages[*]}"
    echo

    # Install selected packages
    install_with_dry_run "Terminal tool" "Install Optional Terminal Packages" "${terminal_optional_packages[@]}"
else
    gum style --foreground 226 "No terminal applications selected, skipping installation"
fi
