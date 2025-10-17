#!/bin/bash

echo "Setting up prompt..."
cat <<'EOF' >> "$HOME/.zshrc"
PURE_GIT_PULL=0
fpath+=("$(brew --prefix)/share/zsh/site-functions")
autoload -U promptinit; promptinit
prompt pure
EOF

echo "Setting up zshrc..."
echo '[[ ! -f $DOTFILES/zsh/zshrc ]] || source $DOTFILES/zsh/zshrc' >> ~/.zshrc

echo "Adding zsh-autosuggestions to zsh..."
echo 'source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh' >> ~/.zshrc

echo "Adding zsh-syntax-highlighting to zsh..."
echo 'source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh' >> ~/.zshrc

echo "Adding zsh-completions to zsh..."
cat <<'EOF' >> "$HOME/.zshrc"
if type brew &>/dev/null; then
  FPATH=$(brew --prefix)/share/zsh-completions:$FPATH

  autoload -Uz compinit
  compinit
fi
EOF
chmod go-w '/opt/homebrew/share'
chmod -R go-w '/opt/homebrew/share/zsh'
rm -f ~/.zcompdump; compinit

echo "Adding node to PATH..."
echo 'export PATH="/opt/homebrew/opt/node@22/bin:$PATH"' >> ~/.zshrc

echo "Adding gnu-sed to PATH..."
echo 'export PATH="/opt/homebrew/opt/gnu-sed/libexec/gnubin:$PATH"' >> ~/.zshrc

echo "Adding fzf to zsh..."
echo 'eval "$(fzf --zsh)"' >> ~/.zshrc

echo "Adding zoxide to zsh..."
echo 'eval "$(zoxide init zsh)"' >> ~/.zshrc

echo "Symlinking openjdk to JavaVirtualMachines..."
# Symlink OpenJDK installation to JavaVirtualMachines dir so that it can be used by other apps.
sudo ln -sfn /opt/homebrew/opt/openjdk/libexec/openjdk.jdk /Library/Java/JavaVirtualMachines/openjdk.jdk
# JavaVirtualMachines selects the default version of Java (version used when running Java apps via CLI),
# only recognizes Java installations that are managed by the application.
