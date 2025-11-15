#!/bin/bash

UPDATE() {
  if [ "$2" ]; then
    local OG_CONFIG="$2"
    local OLD_CONFIG="$DOTFILES/old_configs/$(date "+%y.%m.%d-%H.%M.%S")-$(basename $1)" # ~/.dotfiles/old_configs/25.12.13-14.15.16-aerospace/
    # Move the original config to the old_configs dir
    mkdir -p "$DOTFILES/old_configs" # ensure old_configs exists
    mv "$OG_CONFIG" "$OLD_CONFIG" 2>/dev/null

    local NEW_CONFIG="$DOTFILES/$1"
    # Symlink
    ln -s "$NEW_CONFIG" "$2"
  else
    echo "Missing arguments"
  fi
}

setup() {
  if [[ "$DOTFILES" == "" ]]; then # if not defined, fallback to current location (note that user must be inside dotfiles directory)
    export DOTFILES="$PWD"
  fi

  local CONFIGS=($(basename "$DOTFILES"/*/)) # get all dirs inside .dotfiles
  if [ "$1" ]; then
    CONFIGS="$1"
  fi
  local BLACKLIST=("macos" "old_configs") # ignore this dirs

  for config in "${CONFIGS[@]}"; do
    if [[ " ${BLACKLIST[@]} " =~ " ${config} " ]]; then
      continue
    fi

    echo "Setting up $config..."
    if [ -f "$DOTFILES/$config/setup.sh" ]; then
      source "$DOTFILES/$config/setup.sh"
    else # if not setup.sh, default setup fallback
      UPDATE "$config" "$HOME/.config/$config"
    fi
    echo "Done!"

  done
}

if [ "$1" ]; then
  "$1" "$2" "$3"
else
  echo "Saving dotfiles dir location..."
  if [[ "$DOTFILES" == "" ]]; then # if not defined, fallback to current location (note that user must be inside dotfiles directory)
    export DOTFILES="$PWD"
  fi
  if ! grep -q "DOTFILES" "$HOME/.zprofile"; then
    echo "export DOTFILES=$DOTFILES" >> "$HOME/.zprofile"
  fi

  echo "Installing Homebrew..."
  source install.sh homebrew

  echo "Installing packages from Brewfile..."
  source install.sh packages

  setup #configs

  echo "
  Bootstrapping complete!

  Next Steps: Set Up macOS config, run the following in your terminal:

  sudo source macos/setup.sh
  "
fi
