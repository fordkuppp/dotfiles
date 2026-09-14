{ config, pkgs, ... }:

{
  # niri itself is installed via pacman; home-manager only manages the config file.
  xdg.configFile."niri/config.kdl" = {
    source = ./niri/config.kdl;
  };
}
