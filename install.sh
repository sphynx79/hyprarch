#!/usr/bin/env bash
# shellcheck disable=SC2154,SC2317
#|---/ /-+--------------------------+---/ /-|#
#|--/ /--| Main installation script |--/ /--|#
#|-/ /---+---------------------------+/ /---|#

set -e  # Exit immediately if a command exits with a non-zero status

# ========================================
# GLOBAL CONFIGURATION
# ========================================

HYPRARCH="$HOME/.local/share/hyprarch"
CONTENT_START_LINE=12                   # Where phase content begins
TOTAL_PHASES=7                          # Total number of installation phases
COLOR_ACCENT="\e[38;2;62;156;225m"      # Color accent interface

# ========================================
# LOAD GLOBAL FUNCTIONS
# ========================================

if [[ -z "$HYPRARCH_GLOBAL_LOADED" ]]; then
    scrDir=$(dirname "$(realpath "$0")")
    # shellcheck disable=SC1091
    if ! source "${scrDir}/install/global_fn.sh"; then
        echo "Error: unable to load global_fn.sh..."
        exit 1
    fi
fi

# ========================================
# ERROR HANDLING AND SIGNAL MANAGEMENT
# ========================================

# Cleanup interface on exit (show cursor, etc.)
cleanup_interface() {
    tput cnorm 2>/dev/null || true  # Show cursor
    restore_normal_screen
    echo
}

# Give people a chance to retry running the installation
catch_errors() {
    cleanup_interface
    print_log -r "Hyprarch installation failed!"
    print_log -c "You can retry by running: bash $HYPRARCH/install.sh"
}

# Handle Ctrl+C interruption
catch_interrupt() {
    cleanup_interface
    print_log -y "Installation cancelled by user!"
    print_log -c "Installation was interrupted. You can restart it anytime by running:"
    print_log -g "bash $HYPRARCH/install.sh"
    echo
    exit 130  # Standard exit code for SIGINT
}

# Handle termination signals
catch_termination() {
    cleanup_interface
    print_log -r "Installation terminated!"
    print_log -c "Installation was terminated. You can restart it anytime by running:"
    print_log -g "bash $HYPRARCH/install.sh"
    echo
    exit 143  # Standard exit code for SIGTERM
}

# Set up signal handlers and cleanup trap
trap catch_errors ERR
trap catch_interrupt SIGINT     # Ctrl+C
trap catch_termination SIGTERM  # Termination signal
trap cleanup_interface EXIT     # Always cleanup on exit

# ========================================
# INTERFACE MANAGEMENT FUNCTIONS
# ========================================

# Initialise the alternate screen buffer at the start.
init_alternate_screen() {
    # Entra nell'alternate screen buffer (salva lo schermo corrente)
    tput smcup 2>/dev/null || printf '\e[?1049h'
}

# Restore normal screen upon exit
restore_normal_screen() {
    # Esce dall'alternate screen buffer (ripristina lo schermo salvato)
    tput rmcup 2>/dev/null || printf '\e[?1049l'
}

# Initialize the fixed banner interface with safe positioning
setup_fixed_interface() {
    init_alternate_screen
    # Clear screen and hide cursor for clean interface
    clear
    tput civis 2>/dev/null || true  # Hide cursor

    # Display the main logo banner (only once)
    show_logo laseretch 320 --laser-gradient-stops 7fe3ec a0e8bb --cool-gradient-stops d42cae de3764  --final-gradient-stops 8A008A de3764 3e9ce1

    # Wait for animation to complete fully
    sleep 1

    # Position all interface elements at SAFE FIXED positions
    # Using line 18 as safe start point (well below any logo)
    tput cup 8 0

    # Create header separator, vertical bar
    printf "${COLOR_ACCENT}%*s\e[0m\n" "96" "" | tr ' ' '-'

    # Initialize status and progress area
    printf "\e[38;2;62;156;225mHyprarch Installation Progress\e[0m\n"
    sleep 2

    # Progress bar placeholder
    printf "${COLOR_ACCENT}[%50s] 0%% (0/%d)\e[0m\n" "" "$TOTAL_PHASES"

    # Content area separator, vertical bar
    printf "${COLOR_ACCENT}%*s\e[0m\n" "96" "" | tr ' ' '-'

    # Position cursor at content start
    tput cup $CONTENT_START_LINE 0
}

# Clear only the content area (keep logo and progress bar intact)
clear_content_area() {
    local terminal_height
    terminal_height=$(tput lines)

    # Salva posizione cursore
    tput sc 2>/dev/null || true

    # Pulisce dalla linea del contenuto fino alla fine dello schermo visibile
    for ((line=CONTENT_START_LINE; line<terminal_height; line++)); do
        tput cup $line 0
        tput el  # Clear to end of line
    done

    # IMPORTANTE: Pulisce anche il buffer di scrollback se presente
    tput cup $CONTENT_START_LINE 0
    printf '\e[J'  # Clear from cursor to end of screen

    # Riposiziona il cursore all'inizio dell'area contenuto
    tput cup $CONTENT_START_LINE 0
}

# Update the progress bar in the header using fixed positions
update_installation_progress() {
    local current_phase="$1"
    local phase_name="$2"
    local width=50
    local percentage=$((current_phase * 100 / TOTAL_PHASES))
    local filled=$((current_phase * width / TOTAL_PHASES))

    # Save current cursor position
    tput sc 2>/dev/null || true

    # Update status line at fixed position
    tput cup 9 0
    tput el  # Clear line
    printf "\e[37mPhase %d/%d: %s\e[0m" "$current_phase" "$TOTAL_PHASES" "$phase_name"

    # Update progress bar at fixed position
    tput cup 10 0
    tput el  # Clear line
    printf "${COLOR_ACCENT}["
    printf "%*s" "$filled" "" | tr ' ' '#'
    printf "%*s" $((width - filled)) "" | tr ' ' '-'
    printf "] \e[1;33m%d%%\e[0m ${COLOR_ACCENT}(%d/%d)\e[0m" "$percentage" "$current_phase" "$TOTAL_PHASES"

    # Restore cursor position
    tput rc 2>/dev/null || true
}

# Start a new phase with clean content area
start_installation_phase() {
    local phase_num="$1"
    local phase_name="$2"
    local phase_description="$3"

    # Clear previous phase content (keep logo and progress)
    clear_content_area

    # Update header progress
    update_installation_progress "$phase_num" "$phase_name"

    # Display phase information in clean content area
    # echo
    # print_log -b "=== Phase $phase_num/$TOTAL_PHASES: $phase_name ==="
    # print_log -y "$phase_description"
    # echo
}

# Primpost wait to continue
run_with_prompt() {
    local message="$1"
    local func="$2"
    echo

    gum input --placeholder="$message" --prompt="" --placeholder.foreground "#4ecdc4" > /dev/null && $func || catch_interrupt
}

# ========================================
# INSTALLATION PHASES
# ========================================

# Phase 1: System Prerequisites
install_prerequisites() {
    start_installation_phase "1" "Prerequisites" "Checking system requirements and dependencies"

    # print_log -b "Verifying system prerequisites..."
    source "$HYPRARCH/install/preflight/init.sh"

    echo
    print_log -g "Prerequisites verification completed"
}

# Phase 2: Core System Packages
install_core_packages() {
    start_installation_phase "2" "Core Packages" "Installing essential system packages and foundations"

    source "$HYPRARCH/install/config/core/init.sh"

    echo
    print_log -g "Core packages installation completed"
}

# Phase 3: Terminal Tools and Utilities
install_terminal_tools() {
    start_installation_phase "3" "Terminal Tools" "Setting up terminal applications and command-line utilities"

    # print_log -b "Installing terminal tools and utilities..."
    source "$HYPRARCH/install/config/terminal/init.sh"

    echo
    print_log -g "Terminal tools installation completed"
}

# Phase 4: Development Environment
install_development_tools() {
    start_installation_phase "4" "Development Tools" "Installing development packages and programming tools"

    # print_log -b "Setting up development environment..."
    source "$HYPRARCH/install/config/development/init.sh"

    echo
    print_log -g "Development tools installation completed"
}

# Phase 5: Desktop Applications
install_desktop_applications() {
    start_installation_phase "5" "Desktop Applications" "Installing desktop applications and user interface tools"

    # print_log -b "Installing desktop applications..."
    source "$HYPRARCH/install/config/desktop/init.sh"

    echo
    print_log -g "Desktop applications installation completed"
}

# Phase 6: Postflight Setting
install_postflight_setting () {
    start_installation_phase "6" "Postflight Settings" "Add setting applications"

    print_log -b "Sync configuration..."
    source "$HYPRARCH/install/postflight/init.sh"

    echo
    print_log -g "Postflight Settings installation completed"
}

# Phase 7: Final Configuration and Cleanup
finalize_installation() {
    start_installation_phase "7" "Final Configuration" "Applying final settings and completing installation"

    # Update system databases
    print_log -b "Updating system databases..."
    if sudo pacman -Syyu --noconfirm > /dev/null 2>&1; then
        print_log -g "System packages updated successfully"
    else
        print_log -y "System update had issues (non-critical)"
    fi

    # Update locate database if available
    if command -v updatedb &>/dev/null; then
        print_log -b "Updating file location database..."
        if sudo updatedb 2>/dev/null; then
            print_log -g "File location database updated"
        else
            print_log -y "File location database update had issues (non-critical)"
        fi
    fi

    echo
    print_log -g "Final configuration completed"
}

# ========================================
# MAIN INSTALLATION ORCHESTRATOR
# ========================================

main_installation() {
    if [ "${flg_DryRun}" -eq 1 ]; then
        print_log -n "[test-run] " -b "enabled :: " "Testing without executing"
    fi

    # Initialize the fixed banner interface
    setup_fixed_interface

    #Welcome message in initial content area
    echo
    print_log -b "Starting Hyprarch installation process..."
    print_log -c "This installer will guide you through setting up your Hyprland environment"
    print_log -c "Each phase will show only its current progress and messages"
    echo
    sleep 4

    # Execute all installation phases in sequence
    # Each phase clears previous content and shows only current step
    install_prerequisites                                                          # Phase 1/7
    run_with_prompt "Installing core system packages." "install_core_packages"     # Phase 2/7
    run_with_prompt "Installing terminal tools" "install_terminal_tools"           # Phase 3/7
    run_with_prompt "Installing development tools" "install_development_tools"     # Phase 4/7
    run_with_prompt "Installing desktop tools" "install_desktop_applications"      # Phase 5/7
    run_with_prompt "Installing postflight setting" "install_postflight_setting"   # Phase 6/7
    run_with_prompt "Finalize installation" "finalize_installation"                # Phase 7/7

    # Final completion phase
    start_installation_phase "$TOTAL_PHASES" "Complete" "Installation finished successfully"

    gum style \
    --foreground 51 --border-foreground 51 --border normal \
    --align center --width 50 --margin "1 2" --padding "1 3" \
    '* Installation Complete! *'

    # Optional reboot prompt
    echo
    # if gum confirm "Reboot system now to apply all changes?"; then
    #     print_log -b "Rebooting system..."
    #     sudo reboot
    # else
    #     print_log -y "Reboot skipped - please reboot manually when convenient"
    # fi
}

# ========================================
# SCRIPT ENTRY POINT
# ========================================

# Ensure we're running with proper permissions and environment
if [[ $EUID -eq 0 ]]; then
    echo -e "\e[31mThis script should not be run as root!\e[0m"
    echo -e "\e[31mPlease run as a regular user (script will prompt for sudo when needed)\e[0m"
    exit 1
fi

# Verify minimum terminal size for proper display
if [[ $(tput cols) -lt 60 || $(tput lines) -lt 25 ]]; then
    echo -e "\e[31mTerminal too small! Minimum required: 60x25\e[0m"
    echo -e "\e[31mCurrent size: $(tput cols)x$(tput lines)\e[0m"
    echo -e "\e[31mPlease resize your terminal or use fullscreen mode\e[0m"
    exit 1
fi

# Start the installation process
export flg_DryRun=1
main_installation

# Script completed successfully
print_log -g "Installation script completed successfully"
exit 0
