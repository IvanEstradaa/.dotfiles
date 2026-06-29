#!/bin/bash

(
	APPS=(
		"Hammerspoon"
		"OpenVPN Connect" # close window
		"Raycast" # hide
		"Nextcloud"
		"AlDente"
		"WezTerm"
	)

	for app in "${APPS[@]}"; do
		open -a "$app"
	done

	sleep 4

	# openvpn in background
	"/Applications/OpenVPN Connect/OpenVPN Connect.app/Contents/MacOS/OpenVPN Connect" --minimize

	hs -c "boot()"
) &

sleep 0.5

# Terminate itself
(
	osascript -e 'tell application "Terminal" to close (every window whose name contains "boot.command")'
	pkill -f Terminal &> /dev/null # Optional
) &
