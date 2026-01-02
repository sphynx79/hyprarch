#!/usr/bin/env bash
# shellcheck disable=SC2154
#|---/ /--+-----------------------------+-----/ /|#
#|--/ /---| Setting powr profile script |----/ /-|#
#|-/ /---+------------------------------+---/ /--|#

# Setting the performance profile can make a big difference. By default, most systems seem to start in balanced mode,
# even if they're not running off a battery. So let's make sure that's changed to performance.
if gum confirm "Do you want install power profile setting?"; then
    if gum spin --spinner pulse --title "Install power-profiles-daemon packages..." -- \
       yay -S --noconfirm power-profiles-daemon; then
        gum style --foreground 82 "✓ Successfully install power-profiles-daemon packages"
    else
        gum style --foreground 196 "✗ Failed install power-profiles-daemon packages"
    fi

    if ls /sys/class/power_supply/BAT* &>/dev/null; then
      # This computer runs on a battery
      powerprofilesctl set balanced || true

      # Enable battery monitoring timer for low battery notifications
      systemctl --user enable --now omarchy-battery-monitor.timer || true
    else
      # This computer runs on power outlet
      powerprofilesctl set performance || true
    fi
else
    return 0
fi

