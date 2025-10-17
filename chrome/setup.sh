#!/bin/bash

# Reinstall librewolf with --no-quarantine to remove the flags that indicate the app is damaged
brew reinstall librewolf --no-quarantine


########################################
# Set the default browser to LibreWolf #
########################################
until pgrep LibreWolf # wait until is open
do
  open -a "LibreWolf" --new --args -setDefaultBrowser
  # Chromium-based browsers: open -a "Google Chrome" --new --args --make-default-browser
  sleep 3
done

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
# Symlink chrome directory in the LibreWolf Profile directoy #
##############################################################
BROWSER_PATH="$HOME/Library/Application Support/librewolf"

PROFILE="$(sed -n '2s/.*=//p' "$BROWSER_PATH/installs.ini")" # we get the active profile, from the second line inside installs.ini

PROFILE_PATH="$BROWSER_PATH/$PROFILE" # we set the literal path for the active librewolf profile 

source $DOTFILES/bootstrap.sh UPDATE "chrome" "$PROFILE_PATH/chrome" # we symlink the directory with the .css config inside the profile directory 


###################################################################  
# Set toolkit.legacyUserProfileCustomizations.stylesheets to true #
###################################################################
# Check if prefs.js exists
if [[ -f "$PROFILE_PATH/prefs.js" ]]; then
    local SETTING="toolkit.legacyUserProfileCustomizations.stylesheets"

    local CURRENT="$(grep -n "$SETTING" "$PROFILE_PATH/prefs.js")"
    # Check if the setting already exists in the prefs.js
    if [[ ! "$CURRENT" == "" ]]; then
        echo "Setting found in prefs.js. Checking its current value..."
        local VALUE=$(echo $CURRENT | sed -E 's/.*,\s*(.*)\);/\1/')
        
        # Check if it's set to false
        if [[ ! "$VALUE" == " true" ]]; then
            echo "Setting is not true. Changing it value..."
            local LINE_NUM="$(echo $CURRENT | cut -c1)"
            sed "${LINE_NUM}s/.*/user_pref(\"${SETTING}\", true);/" "$PROFILE_PATH/prefs.js" > "$PROFILE_PATH/prefs.js.bak" && mv "$PROFILE_PATH/prefs.js.bak" "$PROFILE_PATH/prefs.js" 
        else
            echo "Setting is already true or has a different value. No changes needed."
        fi
    else
        echo "Setting not found. Appending it to prefs.js..."
        echo 'user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);' >> "$PROFILE_PATH/prefs.js"
    fi
    
    echo "Done!"
else
    echo "Error: prefs.js file not found at $PROFILE_PATH/prefs.js"
    exit 1
fi


######################
# Install extensions #
######################
# Method used: https://askubuntu.com/questions/73474/how-to-install-firefox-addon-from-command-line-in-scripts
EXTENSIONS=(
    "https://addons.mozilla.org/firefox/downloads/file/4442132/sidebery-5.3.3.xpi"
    "https://addons.mozilla.org/firefox/downloads/file/4488139/darkreader-4.9.106.xpi"
    "https://addons.mozilla.org/firefox/downloads/file/4492375/ublock_origin-1.64.0.xpi"
    "https://addons.mozilla.org/firefox/downloads/file/4525374/bitwarden_password_manager-2025.6.1.xpi"
    "https://addons.mozilla.org/firefox/downloads/file/4416483/startpage_private_search-2.0.3.xpi"
    "https://addons.mozilla.org/firefox/downloads/file/4515369/consent_o_matic-1.1.5.xpi"
    "https://addons.mozilla.org/firefox/downloads/file/4522826/libredirect-3.2.0.xpi"
)

# Ensure the extensions directory exists
mkdir -p "$PROFILE_PATH/extensions" 
# Create temporary dir
TEMP_DIR="$(mktemp -d)"

# Loop through the extension URLs and download them
for EXT_URL in "${EXTENSIONS[@]}"; do

  EXT_NAME="$(basename $EXT_URL)"
  TEMP_FILE="$TEMP_DIR/$EXT_NAME"
  
  # Download the extension using curl
  echo "Downloading extension: $EXT_NAME"
  curl -L "$EXT_URL" -o $TEMP_FILE # Save the extension .xpi inside the extensions dir
  # Check if the curl command was successful
  if [[ $? -ne 0 ]]; then
    echo "Error downloading $EXT_NAME. Exiting script."
    exit 1
  fi

  unzip -q $TEMP_FILE mozilla-recommendation.json -d "$TEMP_DIR" # Retrieve a singular file from the .xpi
  EXT_NAME="$(jq -r '.addon_id' mozilla-recommendation.json)" # Fetch extension id from the file https://github.com/Morogos/firefox-extensions-autoinstall

  # Check if the extension already exists to avoid re-downloading
  if [[ -f "$PROFILE_PATH/extensions/$EXT_NAME" ]]; then
    echo "Extension $EXT_NAME already installed. Skipping."
    continue
  fi

  # If not installed copy the .xpi from temp dir into profile dir with the corresponding extension id name
  cp $TEMP_FILE "$PROFILE_PATH/extensions/$EXT_NAME.xpi"

  echo "Installed extension: $EXT_NAME"
done

echo "Extensions installed successfully!"
# Remove temporary dir and its contents
rm -rf $TEMP_DIR

#####################
# Enable extensions #
#####################
# # Method used: https://superuser.com/questions/373276/how-to-enable-extension-when-running-firefox-for-the-first-time 
#
# open -a "LibreWolf" 
# sleep 5 # ensure the extensions.json file is updated with the new installed extensions
# pkill -f "LibreWolf" # close librewolf instance
#
# EXTENSIONS_JSON="$PROFILE_PATH/extensions.json"
#
# cp $EXTENSIONS_JSON "$EXTENSIONS_JSON.bak"
#
# # Update the extensions.json file to enable the extensions
# echo "Enabling installed extensions..."
#
# # Loop through the NAMES array and call jq for each extension ID
# for ext_id in "${NAMES[@]}"; do
#     # Run jq for each extension, enabling it by modifying active and userDisabled fields
#     jq --arg ext_id "$ext_id" '
#         .addons |= map(
#             if .id == $ext_id then
#                 .active = true | .userDisabled = false
#             else .
#             end
#         )
#     ' "$EXTENSIONS_JSON" > "$EXTENSIONS_JSON.tmp" && mv "$EXTENSIONS_JSON.tmp" "$EXTENSIONS_JSON"
#
#     # Check if jq succeeded
#     if [[ $? -ne 0 ]]; then
#         echo "Error updating $EXTENSIONS_JSON for extension $ext_id. Restoring from backup."
#         mv "$EXTENSIONS_JSON.bak" "$EXTENSIONS_JSON"
#         exit 1
#     fi
#
#     echo "Extension $ext_id enabled successfully."
# done
#
# echo "All extensions enabled successfully!"

