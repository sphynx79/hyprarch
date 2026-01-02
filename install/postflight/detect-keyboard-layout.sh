#!/usr/bin/env bash
# shellcheck disable=SC2154
#|---/ /--+------------------------+----/ /|#
#|--/ /---| Keyboard layout script |---/ /-|#
#|-/ /---+-------------------------+--/ /--|#


if gum confirm "Do you want i set keyboard layout for you?"; then
    conf="/etc/vconsole.conf"
    hyprconf="$HOME/.config/hypr/input.conf"
    layout=$(grep -E '^(KEYMAP|XKBLAYOUT|XKBVARIANT)=' "$conf" | head -n1 | cut -d= -f2 | tr -d '"')

    if [ -z "$layout" ]; then
        gum style --foreground="#ff6b6b" "❌ No keyboard configuration found in $conf"
        exit 1
    else
        gum style --foreground="#51cf66" "✅ Found keyboard configuration: '$layout'"
    fi

    input_indent=$(grep "^[[:space:]]*input {" "$hyprconf" | sed 's/input {.*//')
    kb_indent="${input_indent}"

    if grep -q "^[[:space:]]*kb_layout" "$hyprconf"; then
        current=$(grep "^[[:space:]]*kb_layout" "$hyprconf" | cut -d= -f2 | tr -d ' ')
        if [ "$current" = "$layout" ]; then
            gum style --foreground="#74c0fc" "ℹ️  kb_layout already correctly set to '$layout'"
        else
            gum style --foreground="#ffd43b" "🔄 Updating kb_layout from '$current' to '$layout'"
            sed -i "s/^[[:space:]]*kb_layout = .*/${kb_indent}kb_layout = $layout/" "$hyprconf"
            gum style --foreground="#51cf66" "✅ kb_layout updated successfully"
        fi
    else
        gum style --foreground="#845ef7" "➕ Adding kb_layout = $layout"
        sed -i "/^[[:space:]]*input {/a\\${kb_indent}kb_layout = $layout" "$hyprconf"
        gum style --foreground="#51cf66" "✅ kb_layout added successfully"
    fi
else
    return 0
fi
