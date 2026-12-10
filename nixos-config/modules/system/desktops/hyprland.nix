# modules/system/desktops/hyprland.nix
{ inputs, pkgs, ... }:
{
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    withUWSM = true;
  };
  # greetd + tuigreet (replaces ly/SDDM on Hyprland); launches via uwsm.
  # greetd.enable provides the PAM service for the greeter session; no
  # stale ly PAM service remains in this tree.
  services.greetd = {
    enable = true;
    settings.default_session.command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd '${pkgs.uwsm}/bin/uwsm start hyprland.desktop'";
  };
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-hyprland ];

  # Minimal RemoteDesktop portal backend for Hyprland.
  # xdg-desktop-portal-hyprland does not implement
  # org.freedesktop.portal.RemoteDesktop, so KDE Connect remote input fails
  # with "RemoteDesktop portal not authenticated" without this.
  # Only enabled on the Hyprland session (not on openbox/dwm/plasma).
  imports = [ inputs.hyprland-remote-portal.nixosModules.default ];
  services.hyprland-remote-portal = {
    enable = true;
    trustedApps = [
      "org.kde.kdeconnect"
      "kdeconnect"
    ];
  };
}
