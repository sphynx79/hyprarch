#!/usr/bin/env bash
# shellcheck disable=SC2154
#|---/ /--+-------------------------------+-----/ /|#
#|--/ /---| Fix Function Key apple script |----/ /-|#
#|-/ /---+--------------------------------+---/ /--|#

if [[ ! -f /etc/modprobe.d/hid_apple.conf ]]; then
  echo "options hid_apple fnmode=2" | sudo tee /etc/modprobe.d/hid_apple.conf
fi
