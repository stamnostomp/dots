# modules/theme-colors.nix
# This is a central module for theme definitions (colors, cursor, font) to
# avoid import problems. Plain data only - packages are attached where a
# `pkgs` argument is available (home/stamno/theme.nix).
{
  # Cursor theme: classic black macOS arrow from pkgs.apple-cursor
  cursor = {
    name = "macOS";
    size = 24;
  };

  # UI font stack (waybar, wofi, ...). Cherry is the primary bitmap font.
  font = "Cherry, Cozette, JetBrainsMono Nerd Font, Siji, FontAwesome";
  fontSize = "13px";

  colors = {
    background = "#222222";
    surface = "#1c1c1c"; # -- derived
    raised = "#2d2d2d"; # -- derived
    border = "#404c4c"; # -- derived
    foreground = "#c2c2b0";
    muted = "#686858"; # -- derived
    focus = "#90b0d1"; # -- derived
    cursor = "#c2c2b0";
    black = "#111111";
    # Sourcerer ANSI palette (xero/sourcerer sourcerer.Xresources)
    red = "#aa4450";
    green = "#719611";
    yellow = "#ff9800";
    blue = "#6688aa";
    magenta = "#8f6f8f";
    cyan = "#528b8b";
    white = "#d3d3d3";
    brightBlack = "#181818";
    brightRed = "#ff6a6a";
    brightGreen = "#b1d631";
    brightYellow = "#87875f";
    brightBlue = "#90b0d1";
    brightMagenta = "#8181a6";
    brightCyan = "#87ceeb";
    brightWhite = "#c1cdc1";

    # Waybar background matches the Sourcerer background
    waybarbg = "#222222"; # -- derived
  };
}
