# macOS Dotfiles & Dev Environment

A fast, modern macOS development environment setup for polyglot development
(TypeScript, Python, Go, Rust) with AI-assisted coding (Claude Code, Cline).

## What's Included

| Component | Tool | Replaces |
|-----------|------|----------|
| Terminal | **Ghostty** | iTerm2, Terminal.app |
| Editors | **VS Code** + **Zed** | Sublime, Atom |
| Shell | **Zsh** (stock, no framework) | Oh My Zsh, YADR |
| Prompt | **Starship** | Powerlevel10k, Spaceship |
| Plugins | 3 Zsh plugins (direct source) | zplug, antigen |
| Versions | **mise** | nvm, pyenv, goenv, asdf |
| Rust | **rustup** (standalone) | — |
| JS/TS lint | **Biome** | ESLint + Prettier |
| JS/TS pkgs | **pnpm** | npm, yarn |
| Python pkg | **uv** | pip, poetry, pipenv |
| Diffs (CLI) | **delta** | diff-so-fancy |
| Diffs (GUI) | **Meld** | FileMerge, Beyond Compare |
| Dotfiles | **chezmoi** | stow, bare git repo |
| Packages | **Homebrew** + Brewfile | manual installs |

## Quick Start (Fresh Mac)

```bash
# One-liner bootstrap (after Xcode CLI tools):
bash <(curl -fsSL https://raw.githubusercontent.com/<YOU>/dotfiles/main/bootstrap.sh)
```

Or step by step:

```bash
# 1. Install Xcode CLI tools
xcode-select --install

# 2. Clone this repo
git clone https://github.com/<YOU>/dotfiles.git ~/.dotfiles
cd ~/.dotfiles

# 3. Run bootstrap
chmod +x bootstrap.sh
./bootstrap.sh
```

## Repository Structure

```
dotfiles/
├── bootstrap.sh                    # Full macOS setup script
├── CLAUDE.md                       # Claude Code project conventions
├── README.md                       # This file
│
├── dot_zshrc                       # → ~/.zshrc
├── dot_gitconfig                   # → ~/.gitconfig
├── dot_gitignore_global            # → ~/.gitignore_global
│
└── dot_config/
    ├── starship.toml               # → ~/.config/starship.toml
    ├── chezmoi/
    │   └── chezmoi.toml            # → ~/.config/chezmoi/chezmoi.toml
    ├── Code/User/
    │   └── settings.json           # → VS Code settings
    ├── mise/
    │   └── config.toml             # → ~/.config/mise/config.toml
    └── zed/
        └── settings.json           # → ~/.config/zed/settings.json

# Ghostty config lives at:
# macOS: ~/Library/Application Support/com.mitchellh.ghostty/config
# See: ghostty_config (copy manually or symlink)
```

## Using with chezmoi

### Initialize from this repo

```bash
chezmoi init https://github.com/<YOU>/dotfiles.git
chezmoi diff    # Preview changes
chezmoi apply   # Apply dotfiles
```

### Day-to-day workflow

```bash
chezmoi edit ~/.zshrc       # Edit via chezmoi (updates source)
chezmoi diff                # See pending changes
chezmoi apply               # Apply changes
chezmoi cd                  # cd into chezmoi source dir
chezmoi git add .           # Stage changes
chezmoi git commit -m "..."
chezmoi git push
```

### Add a new dotfile

```bash
chezmoi add ~/.config/some/config.toml
# This copies it into the chezmoi source directory
```

## Using without chezmoi (GNU Stow alternative)

If you prefer simplicity over chezmoi's features:

```bash
# Clone to ~/.dotfiles
git clone https://github.com/<YOU>/dotfiles.git ~/.dotfiles

# Symlink everything (rename dot_ prefixes to actual dots first)
# Or use the included install-stow.sh helper
```

## Per-Project Configuration

### mise (tool versions)

Create a `.mise.toml` in any project:

```toml
[tools]
node = "20"
python = "3.11"

[env]
DATABASE_URL = "postgres://localhost:5432/mydb"
```

### Claude Code

Drop a `CLAUDE.md` in your project root to set AI coding conventions.

## Key Commands Cheat Sheet

```bash
# Shell
reload          # Restart shell
mkcd <dir>      # mkdir + cd
killport 3000   # Kill process on port
serve 8080      # Quick HTTP server

# Git
lg              # lazygit (TUI)
gs              # git status -sb
gl              # git log (graph)
g cleanup       # Delete merged branches
g vd            # Visual diff with Meld
g vm            # Visual merge with Meld

# Node / pnpm
p               # pnpm
pi              # pnpm install
pa <pkg>        # pnpm add
pad <pkg>       # pnpm add -D (devDep)
pr <script>     # pnpm run
pd              # pnpm dev
pb              # pnpm build
px <cmd>        # pnpm dlx (like npx)

# Python / uv
uv init         # Create new project
uv add <pkg>    # Add dependency
uv sync         # Install/sync deps
uv run <cmd>    # Run in project venv

# JS/TS / Biome
biome check .   # Lint + format check
biome format .  # Format files
biome lint .    # Lint only

# Navigation
z <partial>     # zoxide — smart cd
Ctrl+R          # fzf — fuzzy history search
Ctrl+T          # fzf — fuzzy file finder

# Kubernetes
k               # kubectl
kx              # kubectx (switch context)
kn              # kubens (switch namespace)
k9s             # Terminal UI for k8s

# AI
claude          # Claude Code CLI
```

## Customization

### Machine-specific overrides

Create `~/.zshrc.local` for machine-specific config that won't be committed:

```bash
# Work machine
export GITHUB_TOKEN="ghp_..."
export AWS_PROFILE="work"
```

### Starship preset

Apply a built-in preset:

```bash
starship preset nerd-font-symbols -o ~/.config/starship.toml
# Then customize from there
```

### Ghostty themes

```bash
ghostty +list-themes    # Browse all 300+ themes
```

### Zed extensions

Install these from the command palette (`Cmd+Shift+P` → "zed: extensions"):

- **Biome** — linting & formatting for JS/TS/JSON/CSS
- **Catppuccin** — theme (auto light/dark with system)
- **Ruff** — Python linting & formatting
- **TOML** — syntax support for config files

## Updating

```bash
# Update all Homebrew packages
brew update && brew upgrade && brew cleanup

# Update language runtimes
mise upgrade

# Update Rust
rustup update

# Update global Node.js packages
pnpm update -g

# Or use the alias:
# (add to .zshrc if you want)
alias update-all="brew update && brew upgrade && brew cleanup && mise upgrade && rustup update && pnpm update -g"
```
