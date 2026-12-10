# modules/system/kdeconnect.nix
{ ... }:

{
  # KDE Connect is disabled by default (minimal RAM footprint).
  # Enable per-host with `programs.kdeconnect.enable = true;` if needed.
  # When enabled on Hyprland, the RemoteDesktop portal backend
  # (hyprland-remote-portal) is wired up in modules/system/desktops/hyprland.nix.
  programs.kdeconnect.enable = false;
}
