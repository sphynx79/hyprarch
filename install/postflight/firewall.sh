#!/usr/bin/env bash
# shellcheck disable=SC2154
#|---/ /-+--------------------------+---/ /-|#
#|--/ /--| Firewall setting script |_--/ /--|#
#|-/ /---+---------------------------+/ /---|#


if gum confirm "Do you want i setting install firefwall (ufw) config?"; then
    # Check if UFW is already active
    if command -v ufw &>/dev/null && sudo ufw status | grep -q "Status: active"; then
        print_log -g "ℹ️  UFW firewall is already active"
        if gum confirm "Do you want to reconfigure UFW firewall rules?"; then
            print_log -b "🔄 Reconfiguring UFW firewall..."
        else
            print_log -y "⏭️ Keeping current UFW configuration"
            return 0
        fi
    else
        print_log -b "🔒 UFW Firewall Setup"
        if ! gum confirm "Do you want to install and configure UFW firewall for security?"; then
            print_log -y "⏭️ UFW firewall setup skipped"
            return 0
        fi
    fi

    # Install UFW if not present
    if ! command -v ufw &>/dev/null; then
        print_log -b "📦 Installing UFW firewall..."
        yay -S --noconfirm --needed ufw >/dev/null
    fi

    print_log -b "🔒 Configuring UFW firewall rules..."

    # Configure firewall rules
    sudo ufw default deny incoming &>/dev/null
    sudo ufw default allow outgoing &>/dev/null
    sudo ufw allow 53317/udp &>/dev/null
    sudo ufw allow 53317/tcp &>/dev/null
    sudo ufw allow 22/tcp &>/dev/null
    sudo ufw --force enable &>/dev/null
    sudo ufw reload &>/dev/null

    print_log -g "✅ UFW firewall configured successfully"
else
    return 0
fi



