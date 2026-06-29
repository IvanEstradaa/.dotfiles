#!/bin/bash

DIRS=(
    #"$HOME"
    "$HOME/Desktop"
    "$HOME/Downloads"
)

if [[ $# -eq 1 ]]; then
  selected=$1
else
  selected=$(fd . "${DIRS[@]}" --type=dir --follow --max-depth=1 --full-path --base-directory $HOME --hidden \
    | sed "s|^$HOME/||" \
    | fzf --margin 10% --color="bw")

  [[ $selected ]] && selected="$HOME/$selected"
fi

[[ ! $selected ]] && exit 0

selected_name=$(basename "$selected" | tr . _)

if ! tmux ls | grep -q "^$selected_name:"; then
  tmux new-session -ds "$selected_name" -c "$selected"
fi

tmux switch-client -t "$selected_name"
