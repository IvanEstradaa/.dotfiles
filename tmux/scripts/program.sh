#!/bin/bash

# Usage: ./tmux-program.sh <TYPE> <NAME> <COMMAND>

TYPE="$1"
NAME="$2"
shift
shift
COMMAND="$@"

SESSION="program"

if [[ $TYPE == "silent" ]]; then
  if ! tmux has-session -t "$SESSION" 2>/dev/null; then
    tmux new-session -d -s "$SESSION" "$COMMAND" 
    tmux rename-window -t $SESSION:1 "$NAME"
  elif ! tmux list-windows -t "$SESSION" | grep -q "^.*: $NAME"; then
    tmux new-window -n "$NAME" -t "$SESSION" "$COMMAND"
  fi
fi

if [[ $TYPE == "session" ]]; then 
  # Check if session doesnt exists
  if ! tmux has-session -t "$SESSION" 2>/dev/null; then
    # create session with a given a command inside
    tmux new-session -d -s "$SESSION" "$COMMAND"
    tmux rename-window -t $SESSION:1 "$NAME"
  else
    TYPE="window"
    CURRENT="$SESSION"
  fi
  # switch to session
  tmux switch -t "$SESSION"
fi

if [[ $TYPE == "window" ]]; then 
  if [[ ! "$CURRENT" == "$SESSION" ]]; then
    # Get current tmux session
    CURRENT=$(tmux display-message -p '#S')
  fi
  # Check if the window exists
  if tmux list-windows -t "$CURRENT" | grep -q "^.*: $NAME"; then
    # Switch to existing window
    tmux select-window -t "$CURRENT:$NAME"
  else
    # Create new window and run the command
    tmux new-window -n "$NAME" -t "$CURRENT" "$COMMAND"
  fi
fi
