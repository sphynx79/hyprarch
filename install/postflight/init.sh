#!/usr/bin/env bash
# shellcheck disable=SC2154
#|---/ /---+---------------------------+-------/ /|#
#|--/ /----| Postinstall config script |------/ /-|#
#|-/ /-----+---------------------------+-----/ /--|#

if [[ -z "$HYPRARCH_GLOBAL_LOADED" ]]; then
    scrDir=$(dirname "$(realpath "$0")")
    # shellcheck disable=SC1091
    if ! source "${scrDir}/install/global_fn.sh"; then
        echo "Error: unable to global_fn.sh..."
        exit 1
    fi
fi


if ! source "${scrDir}/install/postflight/config.sh" 2>/dev/null; then
    echo "error: unable to source ./install/postflight/config.sh..."
    exit 1
fi


if ! source "${scrDir}/install/postflight/theme.sh" 2>/dev/null; then
    print_log -r "error: unable to source ./install/postflight/theme.sh..."
    exit 1
fi

if ! source "${scrDir}/install/postflight/fonts.sh" 2>/dev/null; then
    print_log -r "Error: unable to source ./install/postflight/fonts.sh..."
    exit 1
fi

if ! source "${scrDir}/install/postflight/mimetypes.sh" 2>/dev/null; then
    print_log -r "Error: unable to source ./install/postflight/mimetypes.sh..."
    exit 1
fi

if ! source "${scrDir}/install/postflight/services.sh"; then
    echo "Error: unable to source postflight/services.sh..."
    exit 1
fi

# if ! source "${scrDir}/install/postflight/git.sh"; then
#     echo "Error: unable to source git.sh..."
#     exit 1
# fi

# if ! source "${scrDir}/install/postflight/identification.sh"; then
#     echo "Error: unable to source identification.sh..."
#     exit 1
# fi

# if ! source "${scrDir}/install/postflight/fix-fkeys.sh"; then
#     echo "Error: unable to source fix-fkeys.sh..."
#     exit 1
# fi

# if ! source "${scrDir}/install/postflight/power.sh"; then
#     echo "Error: unable to source power.sh..."
#     exit 1
# fi

# if ! source "${scrDir}/install/postflight/network.sh"; then
#     echo "Error: unable to source network.sh..."
#     exit 1
# fi

# if ! source "${scrDir}/install/postflight/timezones.sh"; then
#     echo "Error: unable to source timezones.sh..."
#     exit 1
# fi

# # TODO: #PRIORITY:4 Vedere lo script di installazione dei driver Nvidia cosa fa
# # e se lo posso migliorare magari prendendolo da Hyde
# # if ! source "${scrDir}/config/postflight/nvidia.sh"; then
# #     echo "Error: unable to source nvidia.sh..."
# #     exit 1
# # fi

# if ! source "${scrDir}/install/postflight/firewall.sh"; then
#     echo "Error: unable to source firewall.sh..."
#     exit 1
# fi

# if ! source "${scrDir}/install/postflight/detect-keyboard-layout.sh"; then
#     echo "Error: unable to source detect-keyboard-layout.sh..."
#     exit 1
# fi
