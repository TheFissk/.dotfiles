#!/usr/bin/env bash
# Link configs from this repo into place. Safe to run repeatedly.
# Existing files that aren't already links are moved to <file>.bak first.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

link() {
  local src="$DOTFILES/$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [[ -e $dst && ! -L $dst ]]; then
    mv "$dst" "$dst.bak"
    echo "backed up $dst -> $dst.bak"
  fi
  ln -sfn "$src" "$dst"
  echo "linked $dst"
}

link git/config              "$HOME/.config/git/config"
link starship/starship.toml  "$HOME/.config/starship.toml"
link mise/config.toml        "$HOME/.config/mise/config.toml"
link lazygit/config.yml      "$HOME/.config/lazygit/config.yml"
link zed/settings.json       "$HOME/.config/zed/settings.json"
link zed/keymap.json         "$HOME/.config/zed/keymap.json"
link ghostty                 "$HOME/.config/ghostty"
link ssh/config              "$HOME/.ssh/config"

# The linked mise config resolves into this repo, which mise would otherwise refuse
command -v mise &>/dev/null && mise trust -q "$DOTFILES/mise/config.toml"

# Hook the repo's bashrc into ~/.bashrc once
line="export DOTFILES=\"$DOTFILES\"; source \"\$DOTFILES/bash/bashrc\""
grep -qxF "$line" "$HOME/.bashrc" 2>/dev/null || echo "$line" >> "$HOME/.bashrc"

# git config and EDITOR call zeditor (Arch's name); Zed's installer names it zed
if ! command -v zeditor &>/dev/null && [[ -x $HOME/.local/bin/zed ]]; then
  ln -sfn "$HOME/.local/bin/zed" "$HOME/.local/bin/zeditor"
fi

echo "Done. Open a new terminal to load the shell config."
