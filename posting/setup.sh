#!/bin/bash

local CONFIG_PATH="$HOME/.config/posting"
mkdir -p $CONFIG_PATH
source $DOTFILES/bootstrap.sh UPDATE "posting/config.yaml" "$CONFIG_PATH/config.yaml"

local THEMES_PATH="$HOME/.local/share/posting/themes"
mkdir -p $THEMES_PATH
source $DOTFILES/bootstrap.sh UPDATE "posting/Black_Metal.yaml" "$THEMES_PATH/Black_Metal.yaml"
