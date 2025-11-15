#!/bin/bash

GURK_PATH="$HOME/Library/Application Support/gurk"
CONFIG_FILE="gurk.toml"

# Remove
rm -rf "$GURK_PATH"

# Create
mkdir -p "$GURK_PATH"

# Symlink
ln -s "$DOTFILES/gurk/$CONFIG_FILE" "$GURK_PATH/$CONFIG_FILE"

# create files dir and Symlink it
rm -rf "$DOTFILES"/gurk/sent
mkdir -p "$GURK_PATH"/files/sent
ln -s "$GURK_PATH"/files/sent "$DOTFILES"/gurk/ 
