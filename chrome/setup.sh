#!/bin/bash

# Remove the flags that indicate LibreWolf app is damaged
xattr -d com.apple.quarantine /Applications/LibreWolf.app


########################################
# Set the default browser to LibreWolf #
########################################
open -a "LibreWolf" --new --args -setDefaultBrowser
# Chromium-based browsers: open -a "Google Chrome" --new --args --make-default-browser

# Run the following osascript script to accept the default browser prompt:
# osascript <<EOF
# tell application "System Events"
#     tell application process "CoreServicesUIAgent"
#         tell window 1
#             tell (first button whose name starts with "Us")
#                 perform action "AXPress"
#             end tell
#         end tell
#     end tell
# end tell
# EOF

pkill -f "LibreWolf" # close librewolf instance


##############################################################
# Symlink chrome directory into LibreWolf's Profile directoy #
##############################################################
BROWSER_PATH="$HOME/Library/Application Support/librewolf"

PROFILE="$(sed -n '2s/.*=//p' "$BROWSER_PATH/installs.ini")" # we get the active profile, from the second line inside installs.ini

PROFILE_PATH="$BROWSER_PATH/$PROFILE" # we set the literal path for the active librewolf profile 

source "$DOTFILES"/bootstrap.sh UPDATE "chrome" "$PROFILE_PATH/chrome" # we symlink the directory with the .css config inside the profile directory 


###################################################################  
# Set toolkit.legacyUserProfileCustomizations.stylesheets to true #
# Set browser.sessionstore.restore_pinned_tabs_on_demand to true  #
# Set browser.toolbars.bookmarks.visibility to "never"					  #
# Set browser.warnOnQuitShortcut to false												  #
###################################################################
update_setting() {
	# Check if prefs.js exists
	if [[ -f "$PROFILE_PATH/prefs.js" ]]; then
		local SETTING="$1" # i.e. "toolkit.legacyUserProfileCustomizations.stylesheets"
		local EXPECTED="$2" # i.e. "true"

		local CURRENT="$(grep -n "$SETTING" "$PROFILE_PATH/prefs.js")"
		# Check if the setting already exists in the prefs.js
		if [[ ! "$CURRENT" == "" ]]; then
			echo "$SETTING found in prefs.js. Checking its current value..."
			local VALUE="$(echo $CURRENT | sed -E 's/.*, \s*(.*)\);/\1/')"

			# Check if value is not the same as we want
			if [[ ! "$VALUE" == "$EXPECTED" ]]; then
				echo "Value of $SETTING is not $EXPECTED. Changing it now..."
				local LINE_NUM="$(echo $CURRENT | cut -c1)"
				sed "${LINE_NUM}s|.*|user_pref(\"${SETTING}\", ${EXPECTED});|" "$PROFILE_PATH/prefs.js" > "$PROFILE_PATH/prefs.js.bak" \
					&& mv "$PROFILE_PATH/prefs.js.bak" "$PROFILE_PATH/prefs.js" 
			else
				echo "$SETTING is already $EXPECTED. No changes needed."
			fi
		else
			echo "$SETTING not found. Appending it to prefs.js..."
			echo "user_pref(\"${SETTING}\", ${EXPECTED});" >> "$PROFILE_PATH/prefs.js"
		fi

		echo "Done!"
	else
		echo "Error: prefs.js file not found at $PROFILE_PATH/prefs.js"
		exit 1
	fi
}
update_setting "toolkit.legacyUserProfileCustomizations.stylesheets" "true"
update_setting "browser.sessionstore.restore_pinned_tabs_on_demand" "true"
update_setting "browser.toolbars.bookmarks.visibility" "\"never\""
update_setting "browser.warnOnQuitShortcut" "false"


###################################
# Remove sidebar.revamp 					#
# Remove browser.tabs.warnOnClose #
# Remove browser.startup.page 		#
###################################
remove_setting() {
	# Check if prefs.js exists
	if [[ -f "$PROFILE_PATH/prefs.js" ]]; then
		local SETTING="$1"   # e.g. "toolkit.legacyUserProfileCustomizations.stylesheets"

		# Does the setting exist?
		if grep -q "$SETTING" "$PROFILE_PATH/prefs.js"; then
			echo "$SETTING found. Deleting it..."

			# Delete the entire matching line
			sed "/user_pref(\"${SETTING}\",/d" "$PROFILE_PATH/prefs.js" > "$PROFILE_PATH/prefs.js.bak" \
				&& mv "$PROFILE_PATH/prefs.js.bak" "$PROFILE_PATH/prefs.js"

			echo "Deleted."
		else
			echo "$SETTING not found. No changes made."
		fi
	else
		echo "Error: prefs.js file not found at $PROFILE_PATH/prefs.js"
		exit 1
	fi
}
remove_setting "sidebar.revamp" # hide sidebar
remove_setting "browser.tabs.warnOnClose"
remove_setting "browser.startup.page" # Disable opening previous windows and tabs


#####################
# Enable extensions #
#####################
update_setting "extensions.autoDisableScopes" "0" # This setting will let extensions be enabled by default (but not for private browsing...)

# Enable installed extension for private browsing
enable_for_private() {
	local EXTENSION_ID="$1"
	local JSON_FILE="$PROFILE_PATH/extension-preferences.json"

	# Check if EXTENSION_ID exists
	if jq -e "has(\"$EXTENSION_ID\")" "$JSON_FILE" > /dev/null; then
		# Check if "permissions" contains "internal:privateBrowsingAllowed"
		if ! jq -e ".\"$EXTENSION_ID\".permissions | index(\"internal:privateBrowsingAllowed\")" "$JSON_FILE" > /dev/null; then
			# If not, add "internal:privateBrowsingAllowed" to the permissions array
			jq ".\"$EXTENSION_ID\".permissions += [\"internal:privateBrowsingAllowed\"]" "$JSON_FILE" > "$JSON_FILE.tmp" && mv "$JSON_FILE.tmp" "$JSON_FILE"
			echo "$EXTENSION_ID enabled for private browsing!"
		else
			echo "$EXTENSION_ID already enabled for private browsing, skipping..."
		fi
	else
		# If EXTENSION_ID doesn't exist, add it with the necessary permissions
		jq ". + {\"$EXTENSION_ID\": {\"permissions\": [\"internal:privateBrowsingAllowed\"], \"origins\": [], \"data_collection\": []}}" "$JSON_FILE" > "$JSON_FILE.tmp" && mv "$JSON_FILE.tmp" "$JSON_FILE"
		echo "$EXTENSION_ID enabled for private browsing!"
	fi
}


######################
# Install extensions #
######################
# Method used: https://askubuntu.com/questions/73474/how-to-install-firefox-addon-from-command-line-in-scripts
install_extension() {
	# Ensure the extensions directory exists
	mkdir -p "$PROFILE_PATH/extensions" 
	# Create temporary dir
	local TEMP_DIR="$(mktemp -d)"

	local EXT_URL="$1"

	local EXT_NAME="$(basename $EXT_URL)"
	local TEMP_FILE="$TEMP_DIR/$EXT_NAME"
	
	# Download the extension using curl
	echo "Downloading extension: $EXT_NAME"
	curl -L "$EXT_URL" -o "$TEMP_FILE" # Save the extension .xpi inside the extensions dir
	# Check if the curl command was successful
	if [[ $? -ne 0 ]]; then
		echo "Error downloading $EXT_NAME. Exiting script."
		exit 1
	fi

	unzip -q "$TEMP_FILE" mozilla-recommendation.json -d "$TEMP_DIR" # Retrieve a singular file from the .xpi
	local EXT_NAME="$(jq -r '.addon_id' $TEMP_DIR/mozilla-recommendation.json)" # Fetch extension id from the file https://github.com/Morogos/firefox-extensions-autoinstall

	# Check if the extension already exists to avoid re-downloading
	if [[ -f "$PROFILE_PATH/extensions/$EXT_NAME.xpi" ]]; then
		echo "Extension $EXT_NAME already installed. Skipping."
	else
		# If not installed copy the .xpi from temp dir into profile dir with the corresponding extension id name
		cp $TEMP_FILE "$PROFILE_PATH/extensions/$EXT_NAME.xpi"
		echo "Installed extension: $EXT_NAME"
	fi

	# Check if extension needs to be enabled for private browsing
	enable_for_private "$EXT_NAME"

	# Remove temporary dir and its contents
	rm -rf "$TEMP_DIR"
}


EXTENSIONS=(
	"https://addons.mozilla.org/firefox/downloads/file/4525374/bitwarden_password_manager-2025.6.1.xpi"
	"https://addons.mozilla.org/firefox/downloads/file/4515369/consent_o_matic-1.1.5.xpi"
	"https://addons.mozilla.org/firefox/downloads/file/4488139/darkreader-4.9.106.xpi"
	"https://addons.mozilla.org/firefox/downloads/file/4522826/libredirect-3.2.0.xpi"
	"https://addons.mozilla.org/firefox/downloads/file/4650561/localcdn_fork_of_decentraleyes-2.6.83.xpi"
  #"https://addons.mozilla.org/firefox/downloads/file/4700632/privacy_badger17-2026.2.20.xpi"
	"https://addons.mozilla.org/firefox/downloads/file/4442132/sidebery-5.3.3.xpi"
	"https://addons.mozilla.org/firefox/downloads/file/4492375/ublock_origin-1.64.0.xpi"
)

# Loop through the extension URLs and download them
for extension in "${EXTENSIONS[@]}"; do
	install_extension "$extension"
done


###################################################
# Miscelaneous: 																	#
# Set startup homepage to sidebery snapshots page #
###################################################
open -a "LibreWolf" && sleep 1 && pkill -f "LibreWolf" # Update librewolf's prefs.json with fresh installed extensions

# Hardcoded. Lookup for Sidebery's web extension uuid
SIDEBERY_UUID="$(sed -n 's/.*extensions.webextensions.uuids", "\(.*\)");/\1/p' $PROFILE_PATH/prefs.js \
	| sed 's/\\"/"/g' \
	| jq -r '."{3c078156-979c-498b-8990-85f7987dd929}"')" # We pass the extension ID

update_setting "browser.startup.homepage" "\"moz-extension://$SIDEBERY_UUID/page.setup/setup.html#snapshots\""
