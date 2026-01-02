#!/usr/bin/env bash
# shellcheck disable=SC2154
#|---/ /----+------------------------+------/ /|#
#|--/ /-----| Aur installation script|-----/ /-|#
#|-/ /------+------------------------+----/ /--|#

if [[ -z "$HYPRARCH_GLOBAL_LOADED" ]]; then
    scrDir=$(dirname "$(realpath "$0")")
    # shellcheck disable=SC1091
    if ! source "${scrDir}/install/global_fn.sh"; then
        echo "Error: unable to global_fn.sh..."
        exit 1
    fi
fi

install_chaotic_aur() {
    # Error handler function
    handle_chaotic_error() {
        print_log -err "Failed to install Chaotic AUR"
        print_log -warn "Reverting changes..."

        # Cleanup on error (with --noconfirm to avoid prompts)
        if pacman-key -l | grep 3056513887B78AEB >/dev/null 2>&1; then
            print_log -y "[cleanup]" -b " :: " "Removing installed key..."
            sudo pacman-key --delete EF925EA60F33D0CB85C44AD13056513887B78AEB 2>/dev/null
        fi

        if pacman -Qq chaotic-keyring 2>/dev/null; then
            print_log -y "[cleanup]" -b " :: " "Removing keyring..."
            sudo pacman -Rns --noconfirm chaotic-keyring 2>/dev/null
        fi

        if pacman -Qq chaotic-mirrorlist 2>/dev/null; then
            print_log -y "[cleanup]" -b " :: " "Removing mirrorlist..."
            sudo pacman -Rns --noconfirm chaotic-mirrorlist 2>/dev/null
        fi

        return 1
    }

    print_log -g "[Installing]" -b " :: " "Chaotic AUR installation started..."

    # Step 1: Install the key (check if already present)
    if ! pacman-key -l | grep 3056513887B78AEB >/dev/null 2>&1; then
        if ! sudo pacman-key --recv-key 3056513887B78AEB --keyserver keyserver.ubuntu.com; then
            print_log -r "[error]" -b " :: " "Failed to install the key"
            handle_chaotic_error
            return 1
        fi
    fi

    # Step 2: Locally sign the key (check if already signed)
    if ! pacman-key -l | grep -A1 3056513887B78AEB | grep -q "\[ultimate\]"; then
        if ! sudo pacman-key --lsign-key 3056513887B78AEB; then
            print_log -r "[error]" -b " :: " "Failed to locally sign the key"
            handle_chaotic_error
            return 1
        fi
    fi

    # Step 3: Install/Update keyring - ALWAYS use direct URL during setup
    if ! pacman -Qq chaotic-keyring >/dev/null 2>&1; then
        if ! sudo pacman -U --noconfirm 'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-keyring.pkg.tar.zst'; then
            print_log -r "[error]" -b " :: " "Failed to install/update the keyring"
            handle_chaotic_error
            return 1
        fi
    fi

    # Step 4: Install/Update mirrorlist - ALWAYS use direct URL during setup
    if ! pacman -Qq chaotic-mirrorlist >/dev/null 2>&1; then
        if ! sudo pacman -U --noconfirm 'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-mirrorlist.pkg.tar.zst'; then
            print_log -r "[error]" -b " :: " "Failed to install/update the mirrorlist"
            handle_chaotic_error
            return 1
        fi
    fi

    # Step 5: Add to pacman.conf (check for duplicates)
    if ! grep -q '\[chaotic-aur\]' /etc/pacman.conf; then
        echo -e "\n[chaotic-aur]\nInclude = /etc/pacman.d/chaotic-mirrorlist" | sudo tee -a /etc/pacman.conf >/dev/null
        if [ $? -ne 0 ]; then
            print_log -r "[error]" -b " :: " "Failed to append Chaotic AUR to pacman.conf"
            handle_chaotic_error
            return 1
        fi
    fi

    # Final step: Refresh package databases
    if ! sudo pacman -Sy > /dev/null 2>&1; then
        print_log -r "[error]" -b " :: " "Failed to refresh package databases"
        handle_chaotic_error
        return 1
    fi

    return 0
}

# Your existing code with the function integrated:

install_yay() {
    # Step 1: Try to install from Chaotic AUR first (if available)
    if grep -q '\[chaotic-aur\]' /etc/pacman.conf; then
        if sudo pacman -S --noconfirm yay > /dev/null 2>&1; then
            return 0
        else
            print_log -y "[fallback]" -b " :: " "yay not found in Chaotic AUR, building from source..."
        fi
    fi

    # Step 2: Install dependencies for building from source
    if ! sudo pacman -S --needed --noconfirm git base-devel; then
        print_log -r "[error]" -b " :: " "Failed to install build dependencies"
        return 1
    fi

    # Step 3: Build and install yay from GitHub
    # Create temporary directory
    temp_dir=$(mktemp -d)
    if [ ! -d "$temp_dir" ]; then
        print_log -r "[error]" -b " :: " "Failed to create temporary directory"
        return 1
    fi

    # Cleanup function for yay installation
    cleanup_yay() {
        rm -rf "$temp_dir"
    }

    # Clone yay repository
    if ! git clone https://aur.archlinux.org/yay-bin.git "$temp_dir/yay-bin"; then
        print_log -r "[error]" -b " :: " "Failed to clone yay repository"
        cleanup_yay
        return 1
    fi

    # Build and install
    cd "$temp_dir/yay-bin" || {
        cleanup_yay
        return 1
    }

    # Build as regular user (makepkg should not be run as root)
    if [[ $EUID -eq 0 ]]; then

        # Find a regular user to run makepkg
        regular_user=$(who | awk '{print $1}' | head -1)
        if [ -z "$regular_user" ]; then
            regular_user="nobody"
        fi

        # Change ownership and run as user
        chown -R "$regular_user:$regular_user" .
        if ! sudo -u "$regular_user" makepkg -si --noconfirm; then
            print_log -r "[error]" -b " :: " "Failed to build yay package"
            cleanup_yay
            return 1
        fi
    else
        # Running as regular user, can run makepkg directly
        if ! makepkg -si --noconfirm; then
            print_log -r "[error]" -b " :: " "Failed to build yay package"
            cleanup_yay
            return 1
        fi
    fi

    # Verify installation
    if command -v yay >/dev/null 2>&1; then
        cleanup_yay
        return 0
    else
        print_log -r "[error]" -b " :: " "yay installation verification failed"
        cleanup_yay
        return 1
    fi
}

# YAY AUR Helper Installation Section
# print_log -g "[YAY] " -b "installa :: " "Checking yay installation..."
if ! command -v yay >/dev/null 2>&1; then
    print_log -sec "preflight" -stat "Yay non found install"
    if [ "${flg_DryRun}" -ne 1 ]; then
        install_yay
    fi
fi

