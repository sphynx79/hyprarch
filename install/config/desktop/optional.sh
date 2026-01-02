#!/bin/bash
# shellcheck disable=SC2154
#|---/ /---+-----------------------------+-----/ /|#
#|--/ /----| Dev pkg installation script |----/ /-|#
#|-/ /-----+---------------------------------/ /--|#

if [[ -z "$HYPRARCH_GLOBAL_LOADED" ]]; then
    scrDir=$(dirname "$(realpath "$0")")
    # shellcheck disable=SC1091
    if ! source "${scrDir}/install/global_fn.sh"; then
        echo "Error: unable to global_fn.sh..."
        exit 1
    fi
fi

# Function to detect GPU and return appropriate screen recorder
get_screen_recorder() {
    if nvidia_detect; then
        echo "wf-recorder"
    else
        echo "wl-screenrec"
    fi
}

# --------------------------------------------------- // Applications
gum style --foreground "#3e9ce1" --bold --margin "1 0" "=== Applications Packages (Optional) ==="

# Define available applications with their descriptions
declare -A app_descriptions=(
    ["vivaldi"]="Advanced browser web browser"
    ["brave"]="Secure and fast web browser"
    ["chromium"]="Chrome based web browser"
    ["dolphin"]="KDE file manager"
    ["nautilus"]="Gnome file manager"
    ["ark"]="KDE archive manager"
    ["okular"]="Document and image viewer"
    ["vim"]="Terminal text editor"
    ["neovim"]="Modern vim text editor"
    ["ffmpegthumbnailer"]="Lightweight video thumbnailer"
    ["obsidian"]="A powerful knowledge in Markdown files"
    ["gnome-calculator"]="Gnome Scientific calculator"
    ["localsend"]="Alternative to AirDrop"
    ["libreoffice"]="A free and powerful office suite"
    ["wps-office"]="Kingsoft Office (WPS Office)"
    ["typora"]="Minimal markdown editor"
    ["xournalpp"]="Notetaking software with PDF annotation support"
    ["screen-recorder"]="Screen recorder (auto-detect GPU: $(get_screen_recorder))"
)

# Define preselected applications (these will appear first and be pre-checked)
preselected_apps=("vivaldi" "dolphin" "ark" "unzip" "okular" "vim")

# Create ordered list: preselected first, then others
ordered_app_options=()
remaining_apps=()

# Add preselected applications first
for app in "${preselected_apps[@]}"; do
    if [[ -n "${app_descriptions[$app]}" ]]; then
        ordered_app_options+=("$app - ${app_descriptions[$app]}")
    fi
done

# Add remaining applications
for app in "${!app_descriptions[@]}"; do
    # Check if app is not in preselected
    if [[ ! " ${preselected_apps[*]} " =~ " ${app} " ]]; then
        remaining_apps+=("$app - ${app_descriptions[$app]}")
    fi
done

# Add remaining apps to ordered list
ordered_app_options+=("${remaining_apps[@]}")

# Show checkbox for selecting applications
gum style --foreground 212 --bold "Select applications to install:"
echo

set +e  # Temporarily disable exit on error
selected_apps=$(gum choose --no-limit --height=15 \
    --selected "vivaldi - ${app_descriptions[vivaldi]}" \
    --selected "dolphin - ${app_descriptions[dolphin]}" \
    --selected "ark - ${app_descriptions[ark]}" \
    --selected "okular - ${app_descriptions[okular]}" \
    --selected "vim - ${app_descriptions[vim]}" \
    "${ordered_app_options[@]}")

gum_exit_code=$?
set -e  # Re-enable exit on error

# Check if gum was interrupted (Ctrl+C usually returns exit code 130 or 1)
if [[ $gum_exit_code -eq 130 ]] || [[ $gum_exit_code -eq 1 && -z "$selected_dev" ]]; then
    # User pressed Ctrl+C during gum choose
    catch_interrupt
fi

# Check if any applications were selected
if [[ -n "$selected_apps" ]]; then
    # Extract only package names from selections
    app_packages=()
    while IFS= read -r line; do
        # Extract package name (before " - ")
        package_name=$(echo "$line" | cut -d' ' -f1)

        # Handle special case for screen recorder
        if [[ "$package_name" == "screen-recorder" ]]; then
            actual_package=$(get_screen_recorder)
            app_packages+=("$actual_package")
            gum style --foreground "#3e9ce1" "🔍 GPU detected: Installing $actual_package for screen recording"
        else
            app_packages+=("$package_name")
        fi
    done <<< "$selected_apps"

    gum style --foreground 82 "Selected applications: ${app_packages[*]}"
    echo

    # Install selected packages
    install_with_dry_run "Desktop" "Install Desktop Optional Packages" "${app_packages[@]}"
else
    gum style --foreground 226 "No applications selected, skipping installation"
fi
