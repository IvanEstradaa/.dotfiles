#!/bin/bash

# Enable the experimental features (it enables the VFS feature): https://docs.nextcloud.com/desktop/3.3/architecture.html?highlight=virtual%20files#virtual-files
# We set it true and add the configuration line in the nextcloud's config file

until pgrep Nextcloud # if Nextcloud not open open it and wait till started
do
  open -a Nextcloud
  sleep 1
done

local NEXTCLOUD_CFG='$HOME/Library/Preferences/Nextcloud/nextcloud.cfg'

# We write the configuration line in the nextcloud's config file: https://docs.nextcloud.com/desktop/3.2/advancedusage.html
if [[ -f "$NEXTCLOUD_CFG" ]]; then
  local SETTING="showExperimentalOptions"

  local CURRENT="$(grep -n "$SETTING" "$NEXTCLOUD_CFG")"

    if [[ ! "$CURRENT" == "" ]]; then
        echo "Setting found in nextcloud.cfg Checking its current value..."
        local VALUE=$(echo $CURRENT | awk -F'=' '{print $2}')

        if [[ ! "$VALUE" == "true" ]]; then
            echo "Setting is not true. Changing its value..."
            local LINE_NUM="$(echo $CURRENT | cut -c1)"
            sed "${LINE_NUM}s/.*/${SETTING}=true/" "$NEXTCLOUD_CFG" > $NEXTCLOUD_CFG.bak && mv $NEXTCLOUD_CFG.bak $NEXTCLOUD_CFG
        else
            echo "Setting is already true. No changes needed."
        fi
    else
        echo "Setting not found. Appending it to nextcloud.cfg ..."
        # writing 'showExperimentalOptions=true' in second line of nextcloud.cfg
        sed "2{h;s/.*/$SETTING=true/;p;g;}" "$NEXTCLOUD_CFG" > $NEXTCLOUD_CFG.bak && mv $NEXTCLOUD_CFG.bak $NEXTCLOUD_CFG
    fi

    echo "Experimental features for Nextcloud enabled!"
else
    echo "Error: $NEXTCLOUD_CFG not found"
    exit 1
fi

pkill -f "Nextcloud"
