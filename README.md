# .dotfiles

Configs and setup scripts for Ubuntu 26.04 LTS with GNOME (Intune-managed work laptop).
The shell config recreates the Omarchy bash defaults used on the previous Arch machine.
CLI tools and languages are managed by mise (`mise/config.toml`).

## New machine

```bash
git clone https://github.com/TheFissk/.dotfiles ~/projects/dotfiles
cd ~/projects/dotfiles
ubuntu/packages.sh apt repos   # apt packages and vendor repos
./install.sh                   # symlink configs, hook bash/bashrc into ~/.bashrc
ubuntu/packages.sh tools       # mise, Zed, Claude Code, then everything in mise/config.toml
ubuntu/gnome.sh                # keybindings and GNOME settings
```

Then:

- Enroll the laptop with the Intune app (`intune-portal`).
- Install the Nerd Font used by Ghostty and Zed: CaskaydiaMono Nerd Font from nerdfonts.com, into `~/.local/share/fonts`.
- `sudo ubuntu-drivers install` for the NVIDIA driver; DisplayLink driver from synaptics.com.
- Sign in to 1Password and turn on its SSH agent and CLI integration (git commit signing uses `op-ssh-sign`).
- `gh auth login`, `sudo tailscale up`.
- Manual installs: herdr app, wiff, fff-mcp.

## Not in this repo

Copy these from the old machine by hand. They hold secrets or host details and this repo is public:

- `~/.ssh/` keys, and `~/.ssh/config.local` (host entries; 1Password Employee vault, "ssh config.local")
- `~/.pgpass`, `~/.pg_service.conf` (1Password Employee vault, same titles)
- `~/.claude/`, `~/.claude.json`
- `~/Work/`, `~/Projects/`, `~/Documents/`

## Layout

- `bash/`: `bashrc` (sourced from `~/.bashrc`), `aliases`, `inputrc`
- `git/`, `starship/`, `mise/`, `lazygit/`, `zed/`, `ghostty/`: configs linked into `~/.config`
- `ssh/config`: shared SSH defaults, linked to `~/.ssh/config`; includes `~/.ssh/config.local`
- `ubuntu/`: package install and GNOME settings scripts
