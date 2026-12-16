# Dotfiles (Nix + Home Manager)

Simple, modular Home Manager configuration for macOS, Linux desktop, and headless servers.

## Layout

```
.
├── flake.nix          # Inputs + machine definitions
├── hosts/             # One small file per computer
│   ├── macbook.nix    # macOS (base + darwin)
│   ├── arch.nix       # Linux desktop (base + linux)
│   └── server.nix     # Headless Linux server (base only)
└── modules/
    ├── base.nix       # Shared CLI/editor config imported by every host
    ├── darwin.nix     # macOS desktop (AeroSpace, Karabiner, skhd, Homebrew, GUI apps)
    ├── linux.nix      # Linux desktop (Sway, GUI apps)
    ├── alacritty.nix
    ├── git.nix
    ├── htop.nix
    ├── nvim.nix
    ├── packages.nix
    ├── qutebrowser.nix
    ├── scripts.nix
    ├── shell.nix
    ├── ssh.nix
    └── tmux.nix
```

## Apply on a Machine

```bash
# On this MacBook (auto-matches your username, or specify #macbook):
home-manager switch --flake ~/dev/dotfiles#macbook

# On Arch Linux desktop:
home-manager switch --flake ~/dev/dotfiles#arch

# On a headless Linux server:
home-manager switch --flake ~/dev/dotfiles#server
```

On a brand-new machine that has Nix installed but not `home-manager` yet:

```bash
nix run home-manager -- switch --flake ~/dev/dotfiles#<host>
```

## Add a New Computer

1. Create `hosts/<name>.nix` importing the modules you want (plus any per-machine overrides):

   ```nix
   { lib, pkgs, ... }:
   {
     imports = [
       ../modules/base.nix
       ../modules/darwin.nix # or ../modules/linux.nix, or omit for headless
     ];

     # Optional per-machine overrides:
     # programs.git.settings.user.email = lib.mkForce "work@company.com";
     # home.packages = with pkgs; [ kubectl ];
   }
   ```

2. Register it in `flake.nix` under `homeConfigurations`:

   ```nix
   work = mkHome {
     system = "aarch64-darwin"; # or "x86_64-linux" / "aarch64-linux"
     username = "your-username";
     host = ./hosts/work.nix;
   };
   ```

3. Stage new files (`git add .`) and run `home-manager switch --flake ~/dev/dotfiles#work`.

## Local / Private Configs

- Private SSH hosts go in `~/.ssh/config.local` (automatically included by `~/.ssh/config`, never committed).
- Qutebrowser quickmarks stay local in `~/.qutebrowser/quickmarks` (macOS) or `~/.config/qutebrowser/quickmarks` (Linux).
