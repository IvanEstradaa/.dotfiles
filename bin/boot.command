#!/bin/bash

APPS=(
  "AeroSpace"
  "WezTerm"
  "OpenVPN Connect" # close window
  "Raycast" # hide
  "Nextcloud"
  "AlDente"
  "Hammerspoon"
)

for app in "${APPS[@]}"; do
  open -a "$app"
done

sleep 3

hs -c "boot()" 

# Terminate itself
(osascript -e 'tell application "Terminal" to close (every window whose name contains "boot.command")') &
killall Terminal &> /dev/null # Optional
