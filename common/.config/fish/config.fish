# fish config — cross-platform (Arch + macOS). Managed via GNU Stow.
# Translated from the former Nix home-manager fish module.
# Plugins are managed by Fisher (see fish_plugins); run `fisher update` after stow.

# ---------------------------------------------------------------------------
# PATH (was home.sessionPath)
# ---------------------------------------------------------------------------
fish_add_path $HOME/.local/bin
fish_add_path $HOME/.dotnet/tools
fish_add_path $HOME/go/bin

# ---------------------------------------------------------------------------
# Session variables (was home.sessionVariables) — OS-specific backend
# ---------------------------------------------------------------------------
if test (uname) = Darwin
    set -gx AWS_VAULT_BACKEND keychain
else
    set -gx AWS_VAULT_BACKEND secret-service
end

# ---------------------------------------------------------------------------
# Always-run init (was shellInit) — Linux only
# ---------------------------------------------------------------------------
if test (uname) = Linux
    # Source nix daemon environment (bass provided by Fisher)
    if type -q bass; and test -e /etc/profile.d/nix-daemon.sh
        bass source /etc/profile.d/nix-daemon.sh
    end

    # nvm is a bash function; wrap it through bass so env changes propagate.
    if type -q bass; and test -f /usr/share/nvm/init-nvm.sh
        function nvm
            bass source /usr/share/nvm/init-nvm.sh ';' nvm $argv
        end
    end
end

# ---------------------------------------------------------------------------
# Interactive-only init (was interactiveShellInit)
# ---------------------------------------------------------------------------
if status is-interactive
    set fish_greeting

    # Editor: plain vim over SSH, nvim locally
    if test -n "$SSH_CONNECTION"
        set -gx EDITOR vim
    else
        set -gx EDITOR nvim
    end

    # Starship first — if a later tool init hangs, the prompt is already up.
    if test "$TERM" != dumb
        starship init fish | source
        enable_transience
    end

    # Tool integrations
    type -q mise;   and mise activate fish | source
    type -q atuin;  and atuin init fish --disable-up-arrow | source
    type -q zoxide; and zoxide init --cmd cd fish | source
    type -q usage;  and usage g completion --usage-cmd 'mise usage' fish mise | source

    # pyenv (kept last; can block on a stale shim)
    set -gx PYENV_ROOT "$HOME/.pyenv"
    if test -d "$PYENV_ROOT/bin"
        fish_add_path $PYENV_ROOT/bin
    end
    type -q pyenv; and pyenv init - fish | source

    # Arch: pkgfile command-not-found handler
    if test -f /usr/share/doc/pkgfile/command-not-found.fish
        source /usr/share/doc/pkgfile/command-not-found.fish
    end

    # quickshell terminal colors (Linux/DMS only; loaded last)
    if test -f ~/.local/state/quickshell/user/generated/terminal/sequences.txt
        cat ~/.local/state/quickshell/user/generated/terminal/sequences.txt
    end

    # --- Aliases (was shellAliases) ---
    alias tg    terragrunt
    alias k8s   kubectl
    alias vim   nvim
    alias clear "printf '\033[2J\033[3J\033[1;1H'"
    alias celar "printf '\033[2J\033[3J\033[1;1H'"
    alias claer "printf '\033[2J\033[3J\033[1;1H'"
    alias pamcan pacman
    alias q     "qs -c ii"
    alias av    aws-vault
    alias lg    lazygit
    alias nb    netbird

    # eza (was programs.eza, icons = auto)
    if type -q eza
        alias ls "eza --icons=auto --group-directories-first"
        alias ll "eza --icons=auto --group-directories-first -l"
        alias la "eza --icons=auto --group-directories-first -la"
        alias lt "eza --icons=auto --tree"
    end
end
