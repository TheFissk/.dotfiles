#!/usr/bin/env bash
# GNOME settings carried over from the Hyprland setup. Safe to re-run.
set -euo pipefail

# Lock on Super+Shift+L (was the Hyprland lock binding)
gsettings set org.gnome.settings-daemon.plugins.media-keys screensaver "['<Super><Shift>l']"

# Super+1..9 switch workspace, Super+Shift+1..9 move window, like Hyprland
gsettings set org.gnome.mutter dynamic-workspaces false
gsettings set org.gnome.desktop.wm.preferences num-workspaces 9
gsettings set org.gnome.mutter workspaces-only-on-primary false
for i in {1..9}; do
  # free Super+N from the dock's "launch app N" shortcuts
  gsettings set org.gnome.shell.keybindings "switch-to-application-$i" "[]"
  gsettings set org.gnome.desktop.wm.keybindings "switch-to-workspace-$i" "['<Super>$i']"
  gsettings set org.gnome.desktop.wm.keybindings "move-to-workspace-$i" "['<Super><Shift>$i']"
done

# Super+Q closes the window, Super+F toggles fullscreen
gsettings set org.gnome.desktop.wm.keybindings close "['<Super>q', '<Alt>F4']"
gsettings set org.gnome.desktop.wm.keybindings toggle-fullscreen "['<Super>f']"

# Super+Return opens Ghostty
base=org.gnome.settings-daemon.plugins.media-keys.custom-keybinding
path=/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/ghostty/
gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "['$path']"
gsettings set "$base:$path" name 'Terminal'
gsettings set "$base:$path" command 'ghostty'
gsettings set "$base:$path" binding '<Super>Return'

# Focus follows the mouse, like Hyprland (no auto-raise)
gsettings set org.gnome.desktop.wm.preferences focus-mode 'sloppy'

# Look and behaviour
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gnome.desktop.interface monospace-font-name 'CaskaydiaMono Nerd Font 10'
gsettings set org.gnome.desktop.peripherals.touchpad tap-to-click true

echo "GNOME settings applied."
