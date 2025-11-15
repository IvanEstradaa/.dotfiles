#!/bin/bash

source "$DOTFILES"/bootstrap.sh UPDATE "zathura" "$HOME/.config/zathura"

# Symlink Zathura plugins into homebrew zathura directory. See: https://github.com/homebrew-zathura/homebrew-zathura?tab=readme-ov-file#install-plugins
d=$(brew --prefix zathura)/lib/zathura ; mkdir -p $d ; for n in cb djvu pdf-mupdf pdf-poppler ps ; do p=$(brew --prefix zathura-$n)/lib$n.dylib ; [[ -f $p ]] && ln -s $p $d ; done
