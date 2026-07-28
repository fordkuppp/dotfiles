# Migrated from home-manager (programs.fish). Plain fish config, Nix-free.

# --- Non-interactive init (was programs.fish.shellInit) ---
# nvm-fish integration
load_nvm >/dev/stderr

status is-interactive; or exit

# --- Interactive init (was programs.fish.interactiveShellInit) ---

# No greeting
set fish_greeting

# Editor
if test -n "$SSH_CONNECTION"
    set -gx EDITOR vim
else
    set -gx EDITOR nvim
end

# Session PATH (was home.sessionPath)
fish_add_path $HOME/.local/bin
fish_add_path $HOME/.dotnet/tools

# Tool integrations
mise activate fish | source
atuin init fish --disable-up-arrow | source
zoxide init --cmd cd fish | source

# pyenv
set -gx PYENV_ROOT "$HOME/.pyenv"
if test -d "$PYENV_ROOT/bin"
    fish_add_path $PYENV_ROOT/bin
end
pyenv init - fish | source

# starship prompt (was programs.starship enableFishIntegration + transience)
starship init fish | source
enable_transience

# pkgfile command-not-found
if test -f /usr/share/doc/pkgfile/command-not-found.fish
    source /usr/share/doc/pkgfile/command-not-found.fish
end

# Fish 4.3 migration cleanup
set --erase --universal fish_key_bindings

# Ctrl-C clears current input
bind ctrl-c 'commandline -r ""'

# --- Aliases (was programs.fish.shellAliases) ---
alias tg terragrunt
alias k8s kubectl
alias vim nvim
alias clear "printf '\033[2J\033[3J\033[1;1H'"
alias celar "printf '\033[2J\033[3J\033[1;1H'"
alias claer "printf '\033[2J\033[3J\033[1;1H'"
alias pamcan pacman
alias q 'qs -c ii'

# eza (was programs.eza, icons = auto)
alias eza 'eza --icons auto'
alias ls eza
alias ll 'eza -l'
alias la 'eza -a'
alias lla 'eza -la'
alias lt 'eza --tree'

# Colors from quickshell (loaded last to prevent plugins from overriding)
if test -f ~/.local/state/quickshell/user/generated/terminal/sequences.txt
    cat ~/.local/state/quickshell/user/generated/terminal/sequences.txt
end
