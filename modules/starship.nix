{ pkgs, ... }:

{
  programs.starship = {
    enable = true;
    # Fish integration is wired manually in modules/fish.nix so the prompt
    # initialises before pyenv/mise/etc. and survives a slow tool init.
    enableFishIntegration = false;
    enableTransience = true;
  };

  xdg.configFile."starship.toml".source = ./starship.toml;
}
