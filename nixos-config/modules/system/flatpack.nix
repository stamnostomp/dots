# modules/system/flatpak.nix
{
  config,
  lib,
  pkgs,
  ...
}:

{
  # Enable Flatpak service
  services.flatpak.enable = true;

  # Configure XDG portals for Flatpak
  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-xapp
    ];
    config.common.default = "*";
  };

  # Add Flathub repository automatically
  systemd.services.flatpak-repo = {
    wantedBy = [ "multi-user.target" ];
    path = [ pkgs.flatpak ];
    script = ''
      flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
    '';
  };

  # Flatpak management tools
  environment.systemPackages = with pkgs; [
    flatpak
    # Flatpak GUI managers for XFCE (uncomment if you want a GUI)
    # warehouse      # Modern Flatpak manager
    # gnome-software # Works without full GNOME (if you want it)
  ];

  # Allow Flatpaks to access fonts and themes
  fonts.fontDir.enable = true;

  # Ensure proper permissions for Flatpak
  security.polkit.enable = true;
}
