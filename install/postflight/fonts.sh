#!/usr/bin/env bash
# shellcheck disable=SC2154
#|---/ /--+--------------------------+-----/ /|#
#|--/ /---| Font installation script |----/ /-|#
#|-/ /---+---------------------------+---/ /--|#

if [[ -z "$HYPRARCH_GLOBAL_LOADED" ]]; then
    scrDir=$(dirname "$(realpath "$0")")
    # shellcheck disable=SC1091
    if ! source "${scrDir}/install/global_fn.sh"; then
        echo "Error: unable to global_fn.sh..."
        exit 1
    fi
fi

font_entries=(
  "Font_CascadiaCove|$HOME/.local/share/fonts"
  "Font_MaterialDesign|$HOME/.local/share/fonts"
  "Font_JetBrainsMono|$HOME/.local/share/fonts"
  "Font_MapleNerd|$HOME/.local/share/fonts"
  "Font_Mononoki|$HOME/.local/share/fonts"
  "Font_NotoSansCJK|$HOME/.local/share/fonts"
  "Font_FiraCode|$HOME/.local/share/fonts"
  "Font_iAWrite|$HOME/.local/share/fonts"
)

print_log -sec "PostFlight" -stat "Installing fonts"
if [ "${flg_DryRun}" -ne 1 ]; then
    for lst in "${font_entries[@]}"; do

        fnt=$(awk -F '|' '{print $1}' <<<"$lst")
        tgt=$(awk -F '|' '{print $2}' <<<"$lst")
        tgt=$(eval "echo $tgt")

        if [ ! -d "${tgt}" ]; then
            if ! mkdir -p "${tgt}"; then
                echo "create" "directory as root instead..."
                sudo mkdir -p "${tgt}"
            fi

        fi

        if [ -w "${tgt}" ]; then
            tar --overwrite -xzf "${scrDir}/resources/fonts/${fnt}.tar.gz" -C "${tgt}/"
        else
            print_log -y "not writable" "Extracting as root: ${tgt} "
            if ! sudo tar --overwrite --xzf "${scrDir}/Source/fonts /${fnt}.tar.gz" -C "${tgt}/" 2>/dev/null; then
                print_log -r "extraction by root FAILED" " giving up..."
            fi
        fi
        # print_log -b "${fnt}.tar.gz" -r " --> " "${tgt}... "

    done

    print_log -b "rebuild" "font cache"
    fc-cache -f
fi

