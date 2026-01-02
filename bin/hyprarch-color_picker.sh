#!/bin/bash

# Script to select a color, convert it to a different format (e.g., Oklch),
# and display a detailed notification with both values.
# Requires: hyprpicker, oklch-color-picker, wl-clipboard, libnotify.
#
# Usage: ./select-convert-color.sh

# --- Variables and Configuration ---
# Default duration for notifications (in ms)
NOTIFICATION_DURATION_NORMAL=4000
NOTIFICATION_DURATION_CRITICAL=6000
NOTIFICATION_DURATION_SUCCESS=8000

# Icons for notifications
ICON_INFO="dialog-information"
ICON_ERROR="dialog-error"
ICON_SUCCESS="applications-graphics" # Or "color-picker" if available in your icon theme

# --- Utility Functions ---

# Function to display an error message and exit.
# $1: Error title
# $2: Detailed message
# $3: Exit code (optional, default 1)
show_error_and_exit() {
    local title="${1:-Unknown Error}"
    local message="${2:-An unexpected error occurred.}"
    local exit_code="${3:-1}"
    notify-send -i "$ICON_ERROR" \
                -u critical \
                -t "$NOTIFICATION_DURATION_CRITICAL" \
                "$title" \
                "$message"
    exit "$exit_code"
}

# Function to check for required dependencies.
# Returns 0 if all dependencies are present, 1 otherwise.
check_dependencies() {
    local missing_deps=()

    command -v hyprpicker >/dev/null 2>&1 || missing_deps+=("hyprpicker")
    command -v oklch-color-picker >/dev/null 2>&1 || missing_deps+=("oklch-color-picker")
    command -v wl-copy >/dev/null 2>&1 || missing_deps+=("wl-clipboard") # wl-copy and wl-paste are included in wl-clipboard
    command -v notify-send >/dev/null 2>&1 || missing_deps+=("libnotify")

    if [ ${#missing_deps[@]} -ne 0 ]; then
        show_error_and_exit \
            "Missing Dependencies" \
            "The following dependencies are required: ${missing_deps[*]}.\nPlease install them and try again." \
            1
    fi

    return 0
}

# --- Main Workflow ---
# Color selection and conversion flow.
color_picker_workflow() {
    # echo "🎨 Starting color selection..." # Removed console message

    # Use hyprpicker to select the color and copy it to the clipboard.
    # The -a option automatically copies to clipboard, -n prevents hyprpicker's own notification.
    hyprpicker -an
    local picker_exit_status=$?

    # Check if the user cancelled the selection (hyprpicker returns non-zero).
    if [ $picker_exit_status -ne 0 ]; then
        notify-send -i "$ICON_INFO" \
                    -u normal \
                    -t "$NOTIFICATION_DURATION_NORMAL" \
                    "ℹ️ Selection Cancelled" \
                    "No color was selected."
        return 1 # Signal that the workflow was cancelled by the user
    fi

    # Small delay to ensure the color has been copied to the clipboard.
    # This is often necessary for CLI tools interacting with Wayland/clipboard.
    sleep 0.1

    # Read the color from the clipboard.
    original_color=$(wl-paste)

    # Verify that a color was actually copied and is in a valid HEX format.
    if [ -z "$original_color" ]; then
        show_error_and_exit \
            "Clipboard Read Error" \
            "The clipboard is empty or the color was not copied correctly by hyprpicker." \
            1
    fi

    # Robust regex to validate a HEX color (#RRGGBB).
    if [[ ! "$original_color" =~ ^#[0-9A-Fa-f]{6}$ ]]; then
        show_error_and_exit \
            "Invalid Color" \
            "The color read from clipboard ('$original_color') is not a valid HEX format (#RRGGBB)." \
            1
    fi

    # echo "Debug: Original color selected = $original_color" # Removed debug message

    # Convert the color using oklch-color-picker.
    # Redirect stderr to /dev/null to suppress non-critical messages.
    converted_color=$(oklch-color-picker -f hex "$original_color" 2>/dev/null)
    conversion_exit_status=$?

    # Verify that the conversion was successful and the result is not empty.
    if [ $conversion_exit_status -ne 0 ] || [ -z "$converted_color" ]; then
        show_error_and_exit \
            "Color Conversion Error" \
            "Could not convert color '$original_color'. Check oklch-color-picker." \
            1
    fi

    # echo "Debug: Converted color = $converted_color" # Removed debug message

    # Copy the converted result to the clipboard.
    echo -n "$converted_color" | wl-copy
    MESSAGE=""
    MESSAGE+="\n"
    MESSAGE+="<span background='$original_color' foreground='white'>    </span> "
    MESSAGE+="<span>$original_color</span>  ▶  "
    MESSAGE+="<span background='$converted_color' foreground='white'>    </span> "
    MESSAGE+="<span>$converted_color</span>"
    MESSAGE+="\n\n"

    notify-send -i "$ICON_SUCCESS" \
                -u normal \
                -t "$NOTIFICATION_DURATION_SUCCESS" \
                -c "transfer" \
                "✅ Converted color copied" \
                "$MESSAGE"

}

# --- Main Script Execution ---
# Check dependencies and run the workflow directly.
if check_dependencies; then
    color_picker_workflow
fi
