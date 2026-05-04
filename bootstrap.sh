#!/usr/bin/env bash
# =============================================================================
# macOS Development Environment Bootstrap
# =============================================================================
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/<YOUR_GITHUB_USER>/dotfiles/main/bootstrap.sh | bash
#
# Or clone and run locally:
#   git clone https://github.com/<YOUR_GITHUB_USER>/dotfiles.git ~/.dotfiles-bootstrap
#   cd ~/.dotfiles-bootstrap && bash bootstrap.sh
#
# This script is idempotent — safe to re-run at any time to update or repair.
# =============================================================================

set -euo pipefail

# -- Colors & helpers ---------------------------------------------------------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m'

info()    { echo -e "${BLUE}[INFO]${NC} $1"; }
success() { echo -e "${GREEN}[OK]${NC} $1"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $1"; }
fail()    { echo -e "${RED}[FAIL]${NC} $1"; exit 1; }

# -- Guard: macOS only --------------------------------------------------------
[[ "$(uname)" == "Darwin" ]] || fail "This script is for macOS only."

echo ""
echo "==========================================="
echo "  macOS Dev Environment Bootstrap"
echo "==========================================="
echo ""

# -- Step 1: Xcode Command Line Tools ----------------------------------------
info "Checking Xcode Command Line Tools..."
if ! xcode-select -p &>/dev/null; then
    info "Installing Xcode Command Line Tools (this may take a few minutes)..."
    xcode-select --install
    echo "Press any key once the Xcode CLI tools installation is complete..."
    read -n 1 -s
else
    success "Xcode Command Line Tools already installed."
fi

# -- Step 2: Homebrew ---------------------------------------------------------
info "Checking Homebrew..."
if ! command -v brew &>/dev/null; then
    info "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
else
    success "Homebrew already installed."
fi

# Ensure Homebrew is on PATH for Apple Silicon (idempotent)
if [[ "$(uname -m)" == "arm64" ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
    BREW_SHELLENV='eval "$(/opt/homebrew/bin/brew shellenv)"'
    if ! grep -qF "$BREW_SHELLENV" "$HOME/.zprofile" 2>/dev/null; then
        echo "$BREW_SHELLENV" >> "$HOME/.zprofile"
    fi
fi

brew update
success "Homebrew ready."

# -- Step 3: Install core tools via Homebrew ----------------------------------
info "Installing core packages..."
brew bundle --file=- <<EOF
# --------------------------------------------------
# Brewfile — core development tools
# --------------------------------------------------

# === Shell & Terminal ===
cask "ghostty"                     # GPU-accelerated terminal
brew "starship"                    # Cross-shell prompt (Rust)
brew "zsh-autosuggestions"         # Fish-style history suggestions
brew "zsh-syntax-highlighting"     # Real-time command syntax coloring
brew "zsh-completions"             # Additional Zsh completions

# === Dotfile & Tool Management ===
brew "chezmoi"                     # Dotfile manager
brew "mise"                        # Polyglot version manager (replaces nvm/pyenv/etc)
brew "stow"                        # Symlink farm manager (optional, if you prefer over chezmoi)

# === Core Dev Tools ===
brew "git"                         # Latest git (not Apple's old one)
brew "git-delta"                   # Better git diffs
brew "gh"                          # GitHub CLI
brew "glab"                        # GitLab CLI
brew "jq"                          # JSON processor
brew "yq"                          # YAML processor
brew "ripgrep"                     # Fast grep (rg)
brew "sift"                        # Fast grep alternative with rich output
brew "gpg"                         # GNU Pretty Good Privacy
brew "fd"                          # Fast find
brew "fzf"                         # Fuzzy finder
brew "bat"                         # cat with syntax highlighting
brew "eza"                         # Modern ls replacement
brew "zoxide"                      # Smarter cd
brew "tldr"                        # Simplified man pages
brew "tree"                        # Directory listing
brew "wget"                        # HTTP downloads
brew "curl"                        # Latest curl
brew "htop"                        # Process viewer
brew "lazygit"                     # Terminal UI for git
brew "neovim"                      # Modern Vim with Lua config and Tree-sitter
brew "tree-sitter-cli"             # tree-sitter binary (required by nvim-treesitter to build parsers)
brew "tmux"                        # Terminal multiplexer (optional)
brew "zellij"                      # Modern terminal multiplexer with stacked panes and named panes

# === Languages & Runtimes (managed by mise, but rustup is separate) ===
brew "rustup"                      # Rust toolchain manager

# === Databases ===
brew "postgresql@18"               # PostgreSQL
brew "libpq"                       # PostgreSQL client libs

# === Containers & K8s ===
brew "docker"                      # Docker CLI
brew "kubectl"                     # Kubernetes CLI
brew "kubectx"                     # Switch k8s contexts/namespaces
brew "helm"                        # Kubernetes package manager
brew "k9s"                         # Terminal UI for Kubernetes

# === Fonts ===
cask "font-jetbrains-mono-nerd-font"   # Primary dev font with Nerd Font glyphs
cask "font-fira-code-nerd-font"        # Alternative

# === Python ===
brew "uv"                          # Fast Python package manager (Astral)

# === JS/TS Tooling ===
brew "pnpm"                        # Fast, disk-efficient package manager
brew "biome"                       # Fast linter & formatter (replaces ESLint + Prettier)

# === macOS utilities ===
brew "duti"                        # Set default apps for file types (macOS Launch Services)

# === Applications ===
cask "visual-studio-code"          # VS Code
cask "zed"                         # Zed editor (fast, Rust-based)
cask "neovide-app"                 # Polished Neovim GUI (smooth animations, cross-platform)
cask "obsidian"                    # Markdown knowledge base (local files, backlinks, graph view)
cask "docker-desktop"              # Docker Desktop
cask "meld"                        # Visual diff/merge tool
# cask "raycast"                   # Spotlight replacement (uncomment if wanted)
# cask "1password"                 # Password manager (uncomment if wanted)
# cask "arc"                       # Arc browser (uncomment if wanted)
EOF

success "Homebrew packages installed."

# -- Step 4: Rust toolchain ---------------------------------------------------
info "Setting up Rust toolchain..."
if ! command -v rustup &>/dev/null || [[ ! -f "$HOME/.cargo/bin/rustc" ]]; then
    rustup-init -y --default-toolchain stable --no-modify-path
    source "$HOME/.cargo/env"
else
    success "Rust toolchain already installed."
fi


# -- Step 5: mise — install language runtimes ---------------------------------
info "Setting up language runtimes via mise..."

# Install global tool versions
mise use --global node@lts
mise use --global python@3.12
mise use --global go@latest

# Add mise shims to PATH for the remainder of this script
# (mise activate is for interactive shells only and triggers nounset errors)
export PATH="$HOME/.local/share/mise/shims:$PATH"

success "Node $(node -v), Python $(python3 --version), Go $(go version | awk '{print $3}') installed."

# -- Step 6: Global Node.js packages (via pnpm) -------------------------------
info "Installing global Node.js packages..."

# Put pnpm global bin on PATH for the remainder of this script
# (dot_zshrc handles the shell config; pnpm setup is not needed)
export PNPM_HOME="$HOME/.local/share/pnpm"
mkdir -p "$PNPM_HOME/bin"
export PATH="$PNPM_HOME/bin:$PNPM_HOME:$PATH"

pnpm add -g \
    typescript \
    tsx

success "Global Node.js packages installed."

# -- Step 7: Python global tools (via uv) -------------------------------------
info "Installing Python tools..."
uv tool install ruff

success "Python tools installed (uv + ruff)."

# -- Step 7c: Claude Code (native install) ------------------------------------
info "Installing Claude Code..."
if command -v claude &>/dev/null; then
    success "Claude Code already installed ($(claude --version))."
else
    # Bootstrap via npx, then hand off to the native installer
    npx --yes @anthropic-ai/claude-code claude install
    success "Claude Code installed to ~/.local/bin/claude."
fi

# -- Step 7b: sift configuration ----------------------------------------------
info "Configuring sift..."
SIFT_CONF="$HOME/.sift.conf"
if [[ ! -f "$SIFT_CONF" ]]; then
    cat > "$SIFT_CONF" <<'SIFT_EOF'
{
  "BinarySkip": true,
  "Git": true,
  "ExcludeDirs": [
    "node_modules",
    ".next",
    ".nuxt",
    "dist",
    "build",
    ".venv",
    "venv",
    ".tox",
    "__pycache__",
    ".pytest_cache",
    ".mypy_cache",
    ".ruff_cache"
  ]
}
SIFT_EOF
    success "sift config written to $SIFT_CONF."
else
    success "sift config already exists at $SIFT_CONF — skipping."
fi

# -- Step 8: fzf shell integration --------------------------------------------
# fzf key bindings and completion (only install if not already set up)
if command -v fzf &>/dev/null && [[ ! -f "$HOME/.fzf.zsh" ]]; then
    "$(brew --prefix)/opt/fzf/install" --key-bindings --completion --no-update-rc --no-bash --no-fish
fi

# -- Step 9: Apply dotfiles via chezmoi ----------------------------------------
info "Applying dotfiles with chezmoi..."
DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
chezmoi init --apply --force --source "$DOTFILES_DIR"
success "Dotfiles applied from $DOTFILES_DIR."

# -- Step 9b: Install Neovim plugins ------------------------------------------
info "Installing Neovim plugins (headless)..."
nvim --headless "+Lazy! sync" +qa 2>/dev/null
success "Neovim plugins installed."

# -- Step 9c: Set Zed as default app for text/code files ----------------------
info "Setting Zed as default app for text/code files..."
ZED_BUNDLE_ID="dev.zed.Zed"
TEXT_EXTS=(
    txt md markdown rst
    js jsx ts tsx mjs cjs
    py pyi
    go
    rs
    rb
    lua
    json jsonc toml yaml yml
    css scss sass less
    sh bash zsh fish
    sql
    c cc cpp cxx h hpp hxx
    java kt kts
    swift
    php
    ini cfg conf env
    gitignore gitattributes
    dockerfile
)
for ext in "${TEXT_EXTS[@]}"; do
    duti -s "$ZED_BUNDLE_ID" ".$ext" all 2>/dev/null || true
done
success "Zed registered as default for ${#TEXT_EXTS[@]} file extensions."

# Neovide for .vim files
duti -s "com.neovide.neovide" ".vim" all 2>/dev/null || true
success "Neovide registered as default for .vim files."

# -- Step 10: macOS system preferences ----------------------------------------
info "Applying macOS preferences..."

# Always show scrollbars
defaults write NSGlobalDomain AppleShowScrollBars -string "Always"

# Disable “natural” (Lion-style) scrolling
defaults write NSGlobalDomain com.apple.swipescrolldirection -bool false

# Disable press-and-hold for keys in favor of key repeat
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false

# Faster key repeat
defaults write NSGlobalDomain KeyRepeat -int 1
defaults write NSGlobalDomain InitialKeyRepeat -int 10

# Expand save panel by default
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true

# Expand print panel by default
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true

# Save to disk (not to iCloud) by default
defaults write NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false

# Automatically quit printer app once the print jobs complete
defaults write com.apple.print.PrintingPrefs "Quit When Finished" -bool true

# Enable full keyboard access for all controls
# (e.g. enable Tab in modal dialogs)
defaults write NSGlobalDomain AppleKeyboardUIMode -int 3

# Show file extensions
defaults write NSGlobalDomain AppleShowAllExtensions -bool true

# Show hidden files in Finder
defaults write com.apple.finder AppleShowAllFiles -bool true

# Show path bar and status bar in Finder
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true

# Default Finder view: list (Nlsv). Other options: icnv (icon), clmv (column), Flwv (gallery)
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"

# Show the Finder preview pane (right side; shows file preview + metadata)
defaults write com.apple.finder ShowPreviewPane -bool true

# Display full POSIX path as Finder window title
defaults write com.apple.finder _FXShowPosixPathInTitle -bool true

# Keep folders on top when sorting by name
defaults write com.apple.finder _FXSortFoldersFirst -bool true

# When performing a search, search the current folder by default
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"

# Disable the warning when changing a file extension
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false

# Enable spring loading for directories
defaults write NSGlobalDomain com.apple.springing.enabled -bool true

# Remove the spring loading delay for directories
defaults write NSGlobalDomain com.apple.springing.delay -float 0

# Show the ~/Library folder
chflags nohidden ~/Library
xattr -d com.apple.FinderInfo ~/Library 2>/dev/null || true

# Show the /Volumes folder
sudo chflags nohidden /Volumes

# Expand the following File Info panes:
# “General”, “Open with”, and “Sharing & Permissions”
defaults write com.apple.finder FXInfoPanesExpanded -dict \
	General -bool true \
	OpenWith -bool true \
	Privileges -bool true

# Apply Finder changes immediately
killall Finder 2>/dev/null || true

# Disable smart quotes and dashes (they mess with code)
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false

# Enable tap to click on trackpad
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
defaults write NSGlobalDomain com.apple.mouse.tapBehavior -int 1

# Don't create .DS_Store files on network or USB volumes
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# Require password immediately after sleep or screen saver begins
defaults write com.apple.screensaver askForPassword -int 1
defaults write com.apple.screensaver askForPasswordDelay -int 0

# Save screenshots to the desktop
defaults write com.apple.screencapture location -string "${HOME}/Desktop/screenshots"

# Save screenshots in PNG format (other options: BMP, GIF, JPG, PDF, TIFF)
defaults write com.apple.screencapture type -string "png"

# Disable shadow in screenshots
defaults write com.apple.screencapture disable-shadow -bool true

# Enable subpixel font rendering on non-Apple LCDs
# Reference: https://github.com/kevinSuttle/macOS-Defaults/issues/17#issuecomment-266633501
defaults write NSGlobalDomain AppleFontSmoothing -int 1

# Enable HiDPI display modes (requires restart)
sudo defaults write /Library/Preferences/com.apple.windowserver DisplayResolutionEnabled -bool true

# Enable the WebKit Developer Tools in the Mac App Store
defaults write com.apple.appstore WebKitDeveloperExtras -bool true

# Enable Debug Menu in the Mac App Store
defaults write com.apple.appstore ShowDebugMenu -bool true

# Enable the automatic update check
defaults write com.apple.SoftwareUpdate AutomaticCheckEnabled -bool true

# Check for software updates daily, not just once per week
defaults write com.apple.SoftwareUpdate ScheduleFrequency -int 1

# Download newly available updates in background
defaults write com.apple.SoftwareUpdate AutomaticDownload -int 1

# Install System data files & security updates
defaults write com.apple.SoftwareUpdate CriticalUpdateInstall -int 1

# Automatically download apps purchased on other Macs
defaults write com.apple.SoftwareUpdate ConfigDataInstall -int 1

# Turn on app auto-update
defaults write com.apple.commerce AutoUpdate -bool true

# Allow the App Store to reboot machine on macOS updates
defaults write com.apple.commerce AutoUpdateRestartRequired -bool true

# Dock: autohide, small icons, fast animation
DOCK_CHANGED=false
if [[ "$(defaults read com.apple.dock autohide 2>/dev/null)" != "1" ]]; then
    DOCK_CHANGED=true
fi
if [[ "$(defaults read com.apple.dock tilesize 2>/dev/null)" != "36" ]]; then
    DOCK_CHANGED=true
fi
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0.3
defaults write com.apple.dock tilesize -int 36
defaults write com.apple.dock magnification -bool false
if [[ "$DOCK_CHANGED" == "true" ]]; then
    killall Dock 2>/dev/null || true
fi

success "macOS preferences applied."

# -- Done ---------------------------------------------------------------------
echo ""
echo "==========================================="
echo -e "  ${GREEN}Bootstrap complete!${NC}"
echo "==========================================="
echo ""
echo "Next steps:"
echo "  1. Restart your terminal (or open Ghostty)"
echo "  2. Run: chezmoi init --apply <YOUR_GITHUB_USER>"
echo "     (if you have a chezmoi repo, otherwise use the starter configs)"
echo "  3. Open VS Code and install the Cline extension"
echo "  4. Open Zed and install extensions: Biome, Catppuccin, Ruff"
echo "  5. Set Ghostty as your default terminal"
echo "  6. Optionally restart your Mac to apply all macOS preferences"
echo ""
echo "Your tools:"
echo "  Terminal:   Ghostty"
echo "  Editors:    VS Code + Zed + Neovim (nvim)"
echo "  Shell:      Zsh + Starship prompt"
echo "  Versions:   mise (Node/Python/Go) + rustup (Rust)"
echo "  Dotfiles:   chezmoi"
echo "  AI:         Claude Code (claude), Cline (VS Code)"
echo ""
