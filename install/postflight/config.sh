#!/usr/bin/env bash

# shellcheck disable=SC2154
# shellcheck disable=SC1091
#|---/ /+--------------------------------+----/ /|#
#|--/ /-| Script install hyprarch configs |--/ /-|#
#|/ /---+--------------------------------+-/ /---|#


if [[ -z "$HYPRARCH_GLOBAL_LOADED" ]]; then
    scrDir=$(dirname "$(realpath "$0")")
    # shellcheck disable=SC1091
    if ! source "${scrDir}/install/global_fn.sh"; then
        echo "Error: unable to global_fn.sh..."
        exit 1
    fi
fi

deploy_psv() {
    while read -r lst; do

        # Skip lines that do not have exactly 4 columns
        if [ "$(awk -F '|' '{print NF}' <<<"${lst}")" -ne 4 ]; then
            if [[ "${lst}" =~ ^\  ]]; then
                echo ""
                print_log -b "${lst}"
            fi
            continue
        fi
        # Skip lines that start with '#' or any space followed by '#'
        if [[ "${lst}" =~ ^[[:space:]]*# ]]; then
            continue
        fi

        ctlFlag=$(awk -F '|' '{print $1}' <<<"${lst}")  # Flag control
        pth=$(awk -F '|' '{print $2}' <<<"${lst}")      # Destination path
        pth=$(eval "echo ${pth}")                       # Expansion variable ${HOME}
        cfg=$(awk -F '|' '{print $3}' <<<"${lst}")      # File/directory config
        pkg=$(awk -F '|' '{print $4}' <<<"${lst}")      # Package dependencies

        # Check if ctlFlag is not one of the values 'O', 'R', 'B', 'S', or 'P'
        # Ignora la riga e passa zlla prossima
        # con continue 2 esco da 2 cicli annidati ma in questo caso forse basta continue 1
        # da testare
        if [[ "${ctlFlag}" = "I" ]]; then
            print_log -r "[ignore] :: " "${pth}/${cfg}"
            continue 2
        fi

        # Start a loop that reads each line from the output of the command enclosed within the process substitution '< <(...)'
        # Check if dependencies are installed
        while read -r pkg_chk; do

            # Call the function pkg_installed with the argument pkg_chk. If the function returns false (the package is not installed), then...
            if ! pkg_installed "${pkg_chk}"; then
                # Print a message stating that the current configuration is being skipped because a dependency is not installed
                print_log -y "[skip] " -r "missing" -b " :: " -y "missing dependency" -g " '${pkg_chk}'" -r " --> " "${pth}/${cfg}"
                # Skip the rest of the current loop iteration and proceed to the next iteration
                continue 2
            fi
        done < <(echo "${pkg}" | xargs -n 1) # It reads the list of dependencies and transforms it into a temporary file that contains the list.

        # Pipe the value of cfg to xargs, which splits it into separate arguments based on spaces, and then pipe the output to a while loop
        echo "${cfg}" | xargs -n 1 | while read -r cfg_chk; do
?
            # Check if the variable pth is empty, if it is, skip the current iteration
            if [[ -z "${pth}" ]]; then continue; fi

            # Remove the HOME directory from the beginning of the path stored in pth and store the result in tgt
            tgt="${pth//${HOME}/}"
            # Combines the destination path with the configuration file.
            crnt_cfg="${pth}/${cfg_chk}"

            # If config not exist and if flag is backup only, next config
            if [ ! -e "${CfgDir}${tgt}/${cfg_chk}" ] && [ "${ctlFlag}" != "B" ]; then
                print_log -y "[skip]" -b "no source" "${CfgDir}${tgt}/${cfg_chk} does not exist"
                continue
            fi

            # If destination directory doesn't exist create
            [[ ! -d "${pth}" ]] && [[ ${flg_DryRun} -ne 1 ]] && mkdir -p "${pth}"

            # If file or directory config destionation exist
            if [ -e "${crnt_cfg}" ]; then
                # Check if the directory specified by BkpDir and tgt exists, if it doesn't, create it
                [[ ! -d "${BkpDir}${tgt}" ]] && [[ ${flg_DryRun} -ne 1 ]] && mkdir -p "${BkpDir}${tgt}"

                case "${ctlFlag}" in
                # Backup only
                "B")
                    [ "${flg_DryRun}" -ne 1 ] && cp -r "${pth}/${cfg_chk}" "${BkpDir}${tgt}"
                    print_log -o "[copy backup]" -b " :: " "${pth}/${cfg_chk}" -g " --> " "${BkpDir}${tgt}..."
                    ;;
                # Move original to Backup and overwrite
                "O")
                    [ "${flg_DryRun}" -ne 1 ] && mv "${pth}/${cfg_chk}" "${BkpDir}${tgt}"
                    [ "${flg_DryRun}" -ne 1 ] && cp -r "${CfgDir}${tgt}/${cfg_chk}" "${pth}"
                    print_log -r "[move to backup]" " > " -r "[overwrite]" -b " :: " "${pth}" -r " <-- " "${CfgDir}${tgt}/${cfg_chk}"
                    ;;
                # Copy original to Backup and force overwrite
                "S")
                    [ "${flg_DryRun}" -ne 1 ] && cp -r "${pth}/${cfg_chk}" "${BkpDir}${tgt}"
                    [ "${flg_DryRun}" -ne 1 ] && cp -rf "${CfgDir}${tgt}/${cfg_chk}" "${pth}"
                    print_log -g "[copy to backup]" " > " -y "[sync]" -b " :: " "${pth}" -r " <--  " "${CfgDir}${tgt}/${cfg_chk}"
                    ;;
                # Copy original to Backup, and not overwrite
                "P")
                    [ "${flg_DryRun}" -ne 1 ] && cp -r "${pth}/${cfg_chk}" "${BkpDir}${tgt}"
                    if ! [ "${flg_DryRun}" -ne 1 ] && cp -rn "${CfgDir}${tgt}/${cfg_chk}" "${pth}" 2>/dev/null; then
                        print_log -g "[copy to backup]" " > " -y "[populate]" -b " :: " "${pth}${tgt}/${cfg_chk}"
                    else
                        print_log -g "[copy to backup]" " > " -y "[preserved]" -b " :: " "${pth}" + 208 " <--  " "${CfgDir}${tgt}/${cfg_chk}"
                    fi
                    ;;
                esac
            else
                # Destination not exist copy config
                if [ "${ctlFlag}" != "B" ]; then
                    [ "${flg_DryRun}" -ne 1 ] && cp -r "${CfgDir}${tgt}/${cfg_chk}" "${pth}"
                    print_log -y "[*populate*]" -b " :: " "${pth}" -r " <--  " "${CfgDir}${tgt}/${cfg_chk}"
                fi
            fi

        done

    done <"${1}"
}

CfgLst="${scrDir}/install_cfg.psv"
CfgDir="${scrDir}/configs"

if [ ! -f "${CfgLst}" ] || [ ! -d "${CfgDir}" ]; then
    print_log -r "ERROR: '${CfgLst}' or '${CfgDir}' does not exist..."
    exit 1
fi

BkpDir="${HOME}/.config/cfg_backups/$(date +'%y%m%d_%Hh%Mm%Ss')"

if [ -d "${BkpDir}" ]; then
    print_log -r "ERROR: ${BkpDir} exists!"
    exit 1
else
    [[ ${flg_DryRun} -ne 1 ]] && mkdir -p "${BkpDir}"
fi

deploy_psv "${CfgLst}"
echo
