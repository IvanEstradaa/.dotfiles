pkill -f "Hammerspoon"

echo "Making Hammerspoon use ./config dir..."
defaults write org.hammerspoon.Hammerspoon MJConfigFile "$HOME/.config/hammerspoon/init.lua" # specify config file

echo "Creating Spoons dir..."
local SPOONS_PATH="$DOTFILES/hammerspoon/Spoons"
mkdir -p "$SPOONS_PATH"

echo "Downloading EmmyLua Spoon for LSP anotations..." # See: https://github.com/Hammerspoon/hammerspoon/discussions/3451
local SPOON="EmmyLua.spoon.zip"
# See: https://www.hammerspoon.org/Spoons/EmmyLua.html
curl -sL "https://github.com/Hammerspoon/Spoons/raw/master/Spoons/$SPOON" -o "$SPOONS_PATH/$SPOON"
unzip "$SPOONS_PATH/$SPOON" -d "$SPOONS_PATH"
rm "$SPOONS_PATH/$SPOON" # remove zip file

# Symlink new hammerspoon config dir and move old config to $DOTFILES/old_configs/
source "$DOTFILES"/bootstrap.sh UPDATE "hammerspoon" "$HOME/.config/hammerspoon"

open -a Hammerspoon

sleep 3

echo "Loading EmmyLua Spoon..."
hs -c "hs.loadSpoon(\"EmmyLua\")"
