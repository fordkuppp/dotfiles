{ config, pkgs, ... }:

{
  programs.fish = {
    enable = true;

    interactiveShellInit = ''
      # No greeting
      set fish_greeting

      # Editor
      if test -n "$SSH_CONNECTION"
          set -gx EDITOR vim
      else
          set -gx EDITOR nvim
      end

      # Starship first — if a later tool init hangs (e.g. pyenv on a stale
      # shim lock) the prompt has already rendered.
      if test "$TERM" != dumb
          starship init fish | source
          enable_transience
      end

      # Tool integrations
      mise activate fish | source
      atuin init fish --disable-up-arrow | source
      zoxide init --cmd cd fish | source
      usage g completion --usage-cmd 'mise usage' fish mise | source

      # pyenv (kept last; can block on a stale ~/.pyenv/shims/.pyenv-shim)
      set -gx PYENV_ROOT "$HOME/.pyenv"
      if test -d "$PYENV_ROOT/bin"
          fish_add_path $PYENV_ROOT/bin
      end
      pyenv init - fish | source

      # pkgfile command-not-found
      if test -f /usr/share/doc/pkgfile/command-not-found.fish
          source /usr/share/doc/pkgfile/command-not-found.fish
      end

      # Fish 4.3 migration cleanup
      set --erase --universal fish_key_bindings

      # Colors from quickshell (loaded last to prevent plugins from overriding)
      if test -f ~/.local/state/quickshell/user/generated/terminal/sequences.txt
          cat ~/.local/state/quickshell/user/generated/terminal/sequences.txt
      end
    '';

    shellInit = ''
      # Source nix daemon environment
      bass source /etc/profile.d/nix-daemon.sh

      # nvm: bash function, can't be sourced directly into fish.
      # Wrap it so each `nvm` call runs through bass and PATH/env changes
      # propagate back to the fish session.
      if test -f /usr/share/nvm/init-nvm.sh
          function nvm
              bass source /usr/share/nvm/init-nvm.sh ';' nvm $argv
          end
      end
    '';

    shellAliases = {
      tg = "terragrunt";
      k8s = "kubectl";
      vim = "nvim";
      clear = "printf '\\033[2J\\033[3J\\033[1;1H'";
      celar = "printf '\\033[2J\\033[3J\\033[1;1H'";
      claer = "printf '\\033[2J\\033[3J\\033[1;1H'";
      pamcan = "pacman";
      q = "qs -c ii";
      av = "aws-vault";
      lg = "lazygit";
    };

    plugins = [
      # bass lets you run bash scripts in fish
      {
        name = "bass";
        src = pkgs.fishPlugins.bass.src;
      }
      {
        name = "colored-man-pages";
        src = pkgs.fishPlugins.colored-man-pages.src;
      }
      {
        name = "plugin-git";
        src = pkgs.fishPlugins.plugin-git.src;
      }
      {
        name = "done";
        src = pkgs.fishPlugins.done.src;
      }
      {
        name = "fzf-fish";
        src = pkgs.fishPlugins.fzf-fish.src;
      }
      {
        name = "plugin-sudope";
        src = pkgs.fishPlugins.plugin-sudope.src;
      }
    ];
  };

  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/.dotnet/tools"
    "$HOME/go/bin"
  ];

  # eza alias needs conditional logic, handled in interactiveShellInit
  programs.eza = {
    enable = true;
    icons = "auto";
  };
}
