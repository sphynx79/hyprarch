#!/bin/bash
# shellcheck disable=SC2154
#|---/ /---+----------------------------------+-----/ /|#
#|--/ /----| Development apps optional script |----/ /-|#
#|-/ /-----+----------------------------------+---/ /--|#

if [[ -z "$HYPRARCH_GLOBAL_LOADED" ]]; then
    scrDir=$(dirname "$(realpath "$0")")
    # shellcheck disable=SC1091
    if ! source "${scrDir}/install/global_fn.sh"; then
        echo "Error: unable to global_fn.sh..."
        exit 1
    fi
fi

# --------------------------------------------------- // Development package optional
gum style --foreground "#3e9ce1" --bold --margin "1 0" "=== Development (Optional) ==="

# Define available development packages with their descriptions
declare -A dev_descriptions=(
    ["asdf-vm"]="Version manager for multiple languages"
    ["lazygit"]="Simple terminal UI for git commands"
    ["mise"]="Alternative version manager for multiple languages"
    ["cargo"]="Rust programming language package manager"
    ["imagemagick"]="Image viewing/manipulation program"
    ["github-cli"]="GitHub CLI tool"
    ["lazydocker"]="Simple terminal UI for docker"
)

# Define preselected packages (these will appear first and be pre-checked)
preselected_dev=("asdf-vm" "lazygit")

# Create ordered list: preselected first, then others
ordered_packages=()
remaining_packages=()

# Add preselected packages first
for pkg in "${preselected_dev[@]}"; do
    if [[ -n "${dev_descriptions[$pkg]}" ]]; then
        ordered_packages+=("$pkg - ${dev_descriptions[$pkg]}")
    fi
done

# Add remaining packages
for pkg in "${!dev_descriptions[@]}"; do
    # Check if package is not in preselected
    if [[ ! " ${preselected_dev[*]} " =~ " ${pkg} " ]]; then
        remaining_packages+=("$pkg - ${dev_descriptions[$pkg]}")
    fi
done

# Add remaining packages to ordered list
ordered_packages+=("${remaining_packages[@]}")

# Show checkbox for selecting development packages
gum style --foreground 212 --bold "📦 Select development packages to install:"
echo

set +e  # Temporarily disable exit on error
selected_dev=$(gum choose --no-limit --height=12 \
    --selected "asdf-vm - ${dev_descriptions[asdf-vm]}" \
    --selected "lazygit - ${dev_descriptions[lazygit]}" \
    --selected "clang - ${dev_descriptions[clang]}" \
    --selected "llvm - ${dev_descriptions[llvm]}" \
    "${ordered_packages[@]}")

gum_exit_code=$?
set -e  # Re-enable exit on error

# Check if gum was interrupted (Ctrl+C usually returns exit code 130 or 1)
if [[ $gum_exit_code -eq 130 ]] || [[ $gum_exit_code -eq 1 && -z "$selected_dev" ]]; then
    # User pressed Ctrl+C during gum choose
    catch_interrupt
fi


# Check if any packages were selected
if [[ -n "$selected_dev" ]]; then
    # Extract only package names from selections
    dev_packages=()
    while IFS= read -r line; do
        # Extract package name (before " - ")
        package_name=$(echo "$line" | cut -d' ' -f1)
        dev_packages+=("$package_name")
    done <<< "$selected_dev"

    gum style --foreground 82 "Selected development packages: ${dev_packages[*]}"
    echo

    # Install selected packages
    install_with_dry_run "Development tool" "Install Optionale Development Packages" "${dev_packages[@]}"
else
    gum style --foreground 226 "No development packages selected, skipping installation"
fi
