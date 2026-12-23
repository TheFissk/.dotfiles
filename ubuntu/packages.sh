#!/usr/bin/env bash
# Install the toolset on Ubuntu 26.04 LTS (GNOME). Safe to re-run: each step skips
# what is already installed. Run as your user; it calls sudo where needed.
# CLI tools and languages come from mise (see mise/config.toml); run ./install.sh
# before the "tools" section so mise finds its config.
# Usage: ubuntu/packages.sh [section...]   sections: apt repos tools
set -euo pipefail

CODENAME="$(. /etc/os-release && echo "$VERSION_CODENAME")"
RELEASE="$(. /etc/os-release && echo "$VERSION_ID")"
KEYRINGS=/etc/apt/keyrings
have() { command -v "$1" &>/dev/null; }

add_repo() { # name key-url "deb line"
  local name=$1 key=$2 line=$3
  [[ -f /etc/apt/sources.list.d/$name.list ]] && return
  sudo install -d -m 0755 "$KEYRINGS"
  local tmp; tmp="$(mktemp)"
  curl -fsSL "$key" -o "$tmp"
  if grep -q -- '-----BEGIN PGP' "$tmp"; then # armored keys need dearmoring; binary ones don't
    sudo gpg --dearmor --yes -o "$KEYRINGS/$name.gpg" "$tmp"
  else
    sudo install -m 0644 "$tmp" "$KEYRINGS/$name.gpg"
  fi
  rm -f "$tmp"
  echo "$line" | sudo tee "/etc/apt/sources.list.d/$name.list" >/dev/null
}

section_apt() {
  sudo apt-get update
  sudo apt-get install -y \
    build-essential git git-lfs curl wget gpg unzip wl-clipboard \
    python3-serial rsync postgresql-client ansible dnsutils nmap \
    gnome-tweaks gnome-shell-extension-manager

  # mise compiles Erlang from source, so these must be in place before the tools
  # section. inotify-tools is for Phoenix live reload, libudev-dev for USB/serial builds.
  sudo apt-get install -y \
    autoconf m4 libncurses-dev libssl-dev \
    libudev-dev pkg-config inotify-tools
}

section_repos() {
  local arch; arch="$(dpkg --print-architecture)"

  add_repo 1password https://downloads.1password.com/linux/keys/1password.asc \
    "deb [arch=$arch signed-by=$KEYRINGS/1password.gpg] https://downloads.1password.com/linux/debian/$arch stable main"
  add_repo github-cli https://cli.github.com/packages/githubcli-archive-keyring.gpg \
    "deb [arch=$arch signed-by=$KEYRINGS/github-cli.gpg] https://cli.github.com/packages stable main"
  add_repo docker https://download.docker.com/linux/ubuntu/gpg \
    "deb [arch=$arch signed-by=$KEYRINGS/docker.gpg] https://download.docker.com/linux/ubuntu $CODENAME stable"
  add_repo tailscale "https://pkgs.tailscale.com/stable/ubuntu/$CODENAME.noarmor.gpg" \
    "deb [signed-by=$KEYRINGS/tailscale.gpg] https://pkgs.tailscale.com/stable/ubuntu $CODENAME main"
  add_repo google-chrome https://dl.google.com/linux/linux_signing_key.pub \
    "deb [arch=$arch signed-by=$KEYRINGS/google-chrome.gpg] https://dl.google.com/linux/chrome/deb/ stable main"

  sudo apt-get update
  sudo apt-get install -y 1password 1password-cli gh tailscale google-chrome-stable \
    docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
  sudo usermod -aG docker,dialout,plugdev "$USER"

  have ghostty || sudo snap install ghostty --classic
}

section_tools() {
  mkdir -p "$HOME/.local/bin"
  export PATH="$HOME/.local/bin:$PATH"

  have mise   || curl -fsSL https://mise.run | sh
  have zed    || curl -f https://zed.dev/install.sh | sh
  have claude || curl -fsSL https://claude.ai/install.sh | bash

  mise trust -q "$(dirname "$(readlink -f "$0")")/../mise/config.toml"
  mise install # everything in mise/config.toml
  mise exec uv -- uv tool install pyocd
}

sections=("$@")
(( ${#sections[@]} )) || sections=(apt repos tools)
for s in "${sections[@]}"; do
  echo "==> $s"
  "section_$s"
done

cat <<'EOF'

Still to do by hand:
  sudo ubuntu-drivers install           # NVIDIA driver
  DisplayLink driver (synaptics.com)
  herdr app, wiff, fff-mcp
Log out and back in for the docker/dialout group changes.
EOF
