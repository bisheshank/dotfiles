# Dotfiles (Nix + nix-darwin + Home Manager)

Modular Nix configuration for macOS (`nix-darwin` + Home Manager), Linux desktop, and headless servers.

## Layout

```
.
├── flake.nix               # Inputs + darwinConfigurations & homeConfigurations
├── hosts/
│   ├── macbook/
│   │   ├── default.nix     # Apple Silicon MacBook ("mudkip", Nix daemon, Homebrew casks)
│   │   └── home.nix        # MacBook Home Manager config (base + darwin)
│   ├── macbook-intel/
│   │   ├── default.nix     # Intel MacBook ("ditto" home server, 26.05 pinned, Lix, no Homebrew)
│   │   └── home.nix        # Intel MacBook Home Manager config (base + darwin)
│   ├── arch.nix            # Linux desktop (base + linux)
│   └── server.nix          # Headless Linux server (base only)
└── modules/
    ├── base.nix            # Shared CLI/editor config imported by every host
    ├── darwin-system.nix   # Shared nix-darwin system config (Tailscale, Zsh, dock defaults)
    ├── darwin.nix          # macOS user config (AeroSpace, Karabiner, Ghostty, Qutebrowser, fonts)
    ├── linux.nix           # Linux desktop (Sway, Ghostty, Qutebrowser)
    ├── ghostty.nix
    ├── git.nix
    ├── htop.nix
    ├── nvim/               # Modular Nixvim config
    │   ├── default.nix     # Options, colorscheme, autocmds
    │   ├── keymaps.nix     # Keybindings
    │   ├── lsp.nix         # LSP, completion, formatting, linting, Treesitter, DAP
    │   └── plugins.nix     # UI & editor plugins
    ├── packages.nix        # Shared CLI & dev tools
    ├── qutebrowser.nix
    ├── scripts.nix
    ├── shell.nix           # Zsh (XDG dotDir), Bash, bat, fzf, direnv
    ├── ssh.nix
    └── tmux.nix
```

## Apply on a Machine

### macOS (`nix-darwin` + Home Manager)

First-time activation (if `/etc/nix/nix.conf`, `/etc/bashrc`, `/etc/zshrc`, or `/etc/zprofile` conflict, move them to `*.before-nix-darwin` first):

```bash
sudo nix --extra-experimental-features 'nix-command flakes' run nix-darwin/master#darwin-rebuild -- switch --flake ~/dev/dotfiles#macbook
```

Subsequent updates:

```bash
# Apple Silicon MacBook (mudkip):
sudo darwin-rebuild switch --flake ~/dev/dotfiles#mudkip
# Intel MacBook (ditto):
sudo darwin-rebuild switch --flake ~/dev/dotfiles#ditto
```

### Linux (Standalone Home Manager)

```bash
# Arch Linux desktop:
home-manager switch --flake ~/dev/dotfiles#arch

# Headless Linux server:
home-manager switch --flake ~/dev/dotfiles#server
```

On a brand-new machine with Nix installed:

```bash
nix run home-manager -- switch --flake ~/dev/dotfiles#<host>
```

## Updating

```bash
nixup      # nix flake update + rebuild/switch
nixswitch  # rebuild/switch without updating flake.lock
```

## Local / Private Configs

- Private SSH hosts go in `~/.ssh/config.local` (automatically included by `~/.ssh/config`, never committed).
- Qutebrowser quickmarks stay local in `~/.qutebrowser/quickmarks` (macOS) or `~/.config/qutebrowser/quickmarks` (Linux).
