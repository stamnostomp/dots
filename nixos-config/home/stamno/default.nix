# home/stamno/default.nix (updated with conditional imports)
{
  config,
  pkgs,
  lib,
  inputs,
  hostname ? "desktop",
  desktopEnvironment ? "hyprland",
  ...
}:

let
  isLaptop = hostname == "laptop";
in
{
  imports = [
    # Import Home Manager modules shared by all configurations
    ./programs.nix
    ./theme.nix
    ../../modules/home/shell
    ../../modules/home/terminal/alacritty.nix
    ../../modules/home/terminal/kitty.nix
    ../../modules/home/browser/firefox.nix
    ../../modules/home/editors/doom-emacs.nix
    ../../modules/home/cad/kicad.nix
  ]
  ++ (
    if isLaptop then
      [
        # Laptop-specific modules and shared notifications/audio
        ../../modules/home/laptop
        ../../modules/home/desktop/dunst.nix
        ../../modules/home/desktop/audio.nix
      ]
    else if desktopEnvironment == "hyprland" then
      [
        # Includes Hyprland, Waybar, notifications, and audio
        ../../modules/home/desktop # hyprland + waybar + dunst + audio
      ]
    else
      [
        # Non-Hyprland sessions: Plasma uses its native notification server,
        # so the shared dunst daemon is only appended for Openbox/dwm below.
        ../../modules/home/desktop/audio.nix
        ../../modules/home/desktops/${desktopEnvironment}.nix
      ]
  )
  # Shared dunst only for the lightweight X11 sessions; Plasma uses its
  # native notification daemon and Hyprland imports its own dunst config.
  ++ lib.optional (builtins.elem desktopEnvironment [
    "openbox"
    "dwm"
  ]) ../../modules/home/desktop/dunst.nix;

  # Home Manager basics
  home.username = "stamno";
  home.homeDirectory = "/home/stamno";
  home.stateVersion = "25.05";

  # Removable-media automounting for every session. The system side
  # (services.udisks2 + gvfs) lives in modules/system/base.nix.
  services.udiskie.enable = true;

  # Let Home Manager install and manage itself
  programs.home-manager.enable = true;

  # Enable Doom Emacs module
  modules.doom-emacs = {
    enable = true;
    # Path to local doom config (symlinked to ~/.doom.d)
    configPath = "${config.home.homeDirectory}/Gits/doom-d";
  };
}
