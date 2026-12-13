# modules/system/desktop.nix
{
  config,
  lib,
  pkgs,
  ...
}:

let
  # Central monochrome palette (single source of truth for TTY/ly theming)
  palette = (import ../theme-colors.nix).colors;
  noHash = lib.removePrefix "#";
in
{

  # Linux console (TTY) palette: black red green yellow blue
  # magenta cyan white, then the bright variants. Applies to all VTs, so
  # ly and every other TTY app render in the monochrome palette.
  console.colors = map noHash [
    palette.black
    palette.red
    palette.green
    palette.yellow
    palette.blue
    palette.magenta
    palette.cyan
    palette.white
    palette.brightBlack
    palette.brightRed
    palette.brightGreen
    palette.brightYellow
    palette.brightBlue
    palette.brightMagenta
    palette.brightCyan
    palette.brightWhite
  ];

  # Enable sound with Pipewire
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # No global services.pipewire.jack.enable: deprecated (global
    # LD_LIBRARY_PATH impurity). SuperCollider uses scoped pipewire.jack
    # (pw-jack libs) in modules/home/editors/doom-emacs.nix instead.
  };

  # Enable OpenGL
  hardware.graphics = {
    enable = true;
  };

  # Enable Bluetooth
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  # Enable ratbagd for gaming mouse configuration
  services.ratbagd.enable = true;

  # GTK portal provides settings support alongside the selected desktop portal.
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

  # Desktop packages
  environment.systemPackages = with pkgs; [
    # Desktop utilities
    firefox-bin
    xdg-utils

    # Additional utilities
    dconf-editor

    # Gaming mouse configuration
    piper
  ];

  # Fish shell
  programs.fish.enable = true;

  # Steam — wrapped with the Millennium client mod loader (theme/plugin
  # support). The wrapper symlinks Millennium's bootstrap libs over
  # libXtst.so.6 in the Steam runtime dirs on first launch.
  programs.steam = {
    enable = true;
    package = pkgs.steam;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };

  # Enable GNOME Keyring
  services.gnome.gnome-keyring.enable = true;


  # KDE Connect is disabled by default in modules/system/kdeconnect.nix; the
  # hyprland-remote-portal for Wayland remote input lives in
  # modules/system/desktops/hyprland.nix.
}
