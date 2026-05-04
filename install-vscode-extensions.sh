#!/usr/bin/env bash
# =============================================================================
# Install VS Code Extensions
# Run: bash install-vscode-extensions.sh
# =============================================================================

set -euo pipefail

extensions=(
    # -- AI -------------------------------------------------------------------
    "saoudrizwan.claude-dev"              # Cline (Claude AI coding assistant)

    # -- Languages & Frameworks -----------------------------------------------
    "biomejs.biome"                       # Biome (linter + formatter, replaces ESLint + Prettier)
    "bradlc.vscode-tailwindcss"           # Tailwind CSS IntelliSense
    "ms-python.python"                    # Python
    "ms-python.vscode-pylance"            # Pylance
    "charliermarsh.ruff"                  # Ruff (Python linter/formatter)
    "golang.go"                           # Go
    "rust-lang.rust-analyzer"             # Rust
    "tamasfe.even-better-toml"            # TOML

    # -- Git & Collaboration --------------------------------------------------
    "eamodio.gitlens"                     # GitLens
    "github.vscode-pull-request-github"   # GitHub PRs

    # -- Containers & Infrastructure ------------------------------------------
    "ms-azuretools.vscode-docker"         # Docker
    "ms-kubernetes-tools.vscode-kubernetes-tools"  # Kubernetes

    # -- DX / Productivity ----------------------------------------------------
    "streetsidesoftware.code-spell-checker"  # Spell check
    "usernamehw.errorlens"                # Inline error display
    "gruntfuggly.todo-tree"               # TODO highlighting
    "PKief.material-icon-theme"           # File icons

    # -- Theme ----------------------------------------------------------------
    "Catppuccin.catppuccin-vsc"           # Catppuccin color theme
    "Catppuccin.catppuccin-vsc-icons"     # Catppuccin icons
)

echo "Installing VS Code extensions..."
for ext in "${extensions[@]}"; do
    echo "  → $ext"
    code --install-extension "$ext" --force 2>/dev/null || echo "    ⚠ Failed: $ext"
done
echo "Done!"
