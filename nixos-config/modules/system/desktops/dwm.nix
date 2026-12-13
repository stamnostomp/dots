{ pkgs, ... }:
let
  # LightDM only knows about system X sessions. Keep the launcher here at
  # system level, while the actual customized session remains owned by Home
  # Manager. This avoids importing HM output into the NixOS module graph.
  dwmSessionLauncher = pkgs.writeShellScriptBin "dwm-session-launcher" ''
    exec "$HOME/.nix-profile/bin/dwm-session" "$@"
  '';

  dwmSession =
    pkgs.runCommand "dwm-session-desktop" { } ''
      mkdir -p "$out/share/xsessions"
      cat > "$out/share/xsessions/dwm-custom.desktop" <<EOF
      [Desktop Entry]
      Name=Customized dwm
      Comment=Home Manager configured dwm session
      Exec=${dwmSessionLauncher}/bin/dwm-session-launcher
      TryExec=${dwmSessionLauncher}/bin/dwm-session-launcher
      Type=Application
      DesktopNames=dwm
      EOF
    ''
    // {
      providedSessions = [ "dwm-custom" ];
    };
in
{
  services.xserver = {
    enable = true;
    windowManager.dwm.enable = true;
    displayManager.lightdm.enable = true;
  };
  services.displayManager.sessionPackages = [ dwmSession ];
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
}
