#!/usr/bin/env bash
#|---/ /+------------------+---/ /|#
#|--/ /-| Global functions |--/ /-|#
#|-/ /--| Prasanth Rangan  |-/ /--|#
#|/ /---+------------------+/ /---|#

set -e


[[ -n "$HYPRARCH_GLOBAL_LOADED" ]] && return 0

scrDir="$(dirname "$(realpath "$0")")"
# cloneDir="$(dirname "${scrDir}")" # fallback, we will use CLONE_DIR now
# cloneDir="${CLONE_DIR:-${cloneDir}}"
confDir="${XDG_CONFIG_HOME:-$HOME/.config}"
cacheDir="${XDG_CACHE_HOME:-$HOME/.cache}/hyprarch"
aurList=("yay" "paru")
shlList=("zsh" "fish")

export scrDir
export confDir
export cacheDir
export aurList
export shlList

pkg_installed() {
    local PkgIn=$1

    if pacman -Q "${PkgIn}" &>/dev/null; then
        return 0
    else
        return 1
    fi
}

chk_list() {
    vrType="$1"
    local inList=("${@:2}")
    for pkg in "${inList[@]}"; do
        if pkg_installed "${pkg}"; then
            printf -v "${vrType}" "%s" "${pkg}"
            # shellcheck disable=SC2163 # dynamic variable
            export "${vrType}" # export the variable // reference of the variable
            return 0
        fi
    done
    # print_log -sec "install" -warn "no package found in the list..." "${inList[@]}"
    return 1
}

pkg_available() {
    local PkgIn=$1

    if pacman -Si "${PkgIn}" &>/dev/null; then
        return 0
    else
        return 1
    fi
}

aur_available() {
    local PkgIn=$1

    # shellcheck disable=SC2154
    if ${aurhlpr} -Si "${PkgIn}" &>/dev/null; then
        return 0
    else
        return 1
    fi
}

nvidia_detect() {
    readarray -t dGPU < <(lspci 2>/dev/null | grep -E "(VGA|3D)" | awk -F ': ' '{print $NF}')
    grep -iq nvidia <<<"${dGPU[*]}"  # Usa [*] invece di [@] per stringa unica
}

prompt_timer() {
    set +e
    unset PROMPT_INPUT
    local timsec=$1
    local msg=$2
    while [[ ${timsec} -ge 0 ]]; do
        echo -ne "\r :: ${msg} (${timsec}s) : "
        read -rt 1 -n 1 PROMPT_INPUT && break
        ((timsec--))
    done
    export PROMPT_INPUT
    echo ""
    set -e
}

install_packages() {
    local packages=("$@")
    local package_list="${packages[*]}"

    gum style --foreground 226 "Installing: $package_list"

    if gum spin --spinner pulse --title "Installing packages..." -- \
        yay -S --noconfirm --needed "${packages[@]}"; then
        gum style --foreground 82 "✓ Successfully installed"
    else
        gum style --foreground 196 "✗ Failed to install some packages"
    fi
}

install_with_dry_run() {
    local sec="$1"
    local stat="$2"
    shift 2  # Rimuove i primi 2 parametri
    local packages=("$@")  # I restanti sono i pacchetti

    print_log -sec "$sec" -stat "$stat"
    if [ "${flg_DryRun}" -eq 1 ]; then
        package_names=$(printf '%s\n' "${packages[@]}" | cut -d' ' -f1 | tr '\n' ' ')
        print_log -g "Would install: " -y "$package_names"
    else
        install_packages "${packages[@]}"
    fi
}

show_logo() {
    clear
    tte -i "$scrDir/logo.txt" --frame-rate "${2:-120}" "${1:-expand}" "${@:3}"
    echo
}

show_subtext() {
    echo "$1" | tte --frame-rate "${3:-640}" "${2:-wipe}"
    echo
}

print_log() {
    while (("$#")); do
        case "$1" in
        -a | +a)
            echo -ne "\e[38;2;62;156;225m$2\e[0m"           # 🔵 BLUe - Accent color
            shift 2
            ;;
        -r | +r)
            echo -ne "\e[31m$2\e[0m"                        # 🔴 RED - For errors, warnings, important elements
            shift 2
            ;;
        -g | +g)
            echo -ne "\e[32m$2\e[0m"                        # 🟢 GREEN - For success, completed operations
            shift 2
            ;;
        -y | +y)
            echo -ne "\e[33m$2\e[0m"                        # 🟡 YELLOW - For warnings, attention information
            shift 2
            ;;
        -b | +b)
            echo -ne "\e[38;2;62;156;225m$2\e[0m"           # 🔵 BLUE - For general information, neutral text
            shift 2
            ;;
        -m | +m)
            echo -ne "\e[35m$2\e[0m"                        # 🟣 MAGENTA - For special highlights
            shift 2
            ;;
        -c | +c)
            echo -ne "\e[36m$2\e[0m"                        # 🔷 CYAN - For secondary information
            shift 2
            ;;
        -wt | +w)
            echo -ne "\e[37m$2\e[0m"                        # ⚪ WHITE - For clear text, highlights
            shift 2
            ;;
        -n | +n)
            echo -ne "\e[96m$2\e[0m"                        # 💠 BRIGHT CYAN - For debug/note information
            shift 2
            ;;
        -stat)
            echo -ne "\e[30;46m $2 \e[0m"                   # 🏷️ BLACK on CYAN BACKGROUND - For status/state
            shift 2
            ;;
        -crit)
            echo -ne "\e[97;41m $2 \e[0m :: "               # ⛔ WHITE on RED BACKGROUND - For critical errors
            shift 2
            ;;
        -warn)
            echo -ne "WARNING :: \e[30;43m $2 \e[0m :: "    # ⚠️ BLACK on YELLOW BACKGROUND - For warnings
            shift 2
            ;;
        +)
            echo -ne "\e[38;5;$2m$3\e[0m"                   # 🎨 CUSTOM COLOR - Uses 256 color palette
            shift 3
            ;;
        -sec)
            echo -ne "\e[32m[$2] \e[0m"                     # 📁 GREEN in BRACKETS - For sections/categories
            shift 2
            ;;
        -err)
            echo -ne "ERROR :: \e[4;31m$2 \e[0m"            # 🚨 UNDERLINED RED - For error messages
            shift 2
            ;;
        *)
            echo -ne "$1"                                   # ⚫ NORMAL - Text without formatting
            shift
            ;;
        esac
    done
    echo ""
}

export HYPRARCH_GLOBAL_LOADED=1

# Export all functions in this file (exluded function start with _)
for func in $(declare -F | awk '{print $3}' | grep -v '^_'); do
    export -f "$func" 2>/dev/null
done
