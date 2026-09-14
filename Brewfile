# macOS package manifest — `brew bundle` from the repo root.
# Stow only symlinks config; this installs the tools those configs expect.

tap "nikitabobko/tap"   # AeroSpace

# --- Shell / prompt / CLI (mirrors the old Nix home.packages) --------------
brew "stow"
brew "fish"
brew "starship"
brew "eza"
brew "zoxide"
brew "atuin"
brew "mise"
brew "fzf"
brew "yazi"
brew "zellij"
brew "neovim"
brew "pyenv"

# --- Tools referenced by fish aliases --------------------------------------
brew "lazygit"          # lg
brew "kubernetes-cli"   # k8s / kubectl
brew "terragrunt"       # tg

# --- Terminal --------------------------------------------------------------
cask "kitty"

# --- Fonts -----------------------------------------------------------------
cask "font-jetbrains-mono-nerd-font"

# --- macOS window-manager stack (niri replacement) -------------------------
cask "aerospace"           # scrollable/tiling WM
cask "karabiner-elements"  # Caps->Hyper/Ctrl remap, key customization
cask "raycast"             # app launcher / clipboard (replaces DMS spotlight)
cask "aws-vault"           # av

# Note: "Drag to Scroll" (middle-click autoscroll) is Mac App Store only,
# not available via brew — install it from the App Store after setup.
