#!/bin/bash

homebrew() {
  # Install Homebrew and Xcode command line tools if not already installed.
  if ! command -v brew &>/dev/null; then
    echo "Installing Xcode command line tools and Homebrew..."
    NONINTERACTIVE=1; sudo /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

    # Run in current session
    eval "$(/opt/homebrew/bin/brew shellenv)"

    if ! command -v brew &>/dev/null; then
      echo "Homebrew installation failed, exiting..."
      exit 1
    fi

    # Add to path
    echo '# Set PATH, MANPATH, etc., for Homebrew.' >> "$HOME/.zprofile"
    echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> "$HOME/.zprofile"
  else
    echo "Homebrew already intalled! Updating..."
    brew update
  fi
}

dotfiles() {
  # clone dotfiles repo into $HOME and cd into it
  echo "Cloning dotfiles repository"
  git clone "https://github.com/IvanEstradaa/.dotfiles.git" "$DOTFILES"
  cd "$DOTFILES" || { echo "Failed to clone dotfiles repository. Please check URL or network connection."; exit 1; }
}

packages() {
  # install packages from brewfile
  brew bundle install --file="$DOTFILES/Brewfile"
}

if [ "$1" ]; then
  $1
else
  echo "Saving dotfiles dir location..."
  if [[ "$DOTFILES" == "" ]]; then # if not defined, fallback to default location
    export DOTFILES="$HOME/.dotfiles"
  fi
  echo "export DOTFILES=$DOTFILES" >> "$HOME/.zprofile"

  homebrew
  dotfiles
  packages

  echo "Starting dotfiles setup"
  sudo source "$DOTFILES/bootstrap.sh" setup

  # Extra: Symlink dotfiles into Desktop
  ln -s "$DOTFILES" "$HOME/Desktop"
  clear

  echo "Press any key to continue with macOS setup (or Ctrl+C to cancel)... 30s remaining..."
  read -t 30 -n 1 -s || echo "Timeout reached. Proceeding with macOS setup."
  sudo source "$DOTFILES/macos/setup.sh"
fi
