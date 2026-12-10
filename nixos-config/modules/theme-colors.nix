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
    background = "#141b1e";
    surface = "#232a2d";
    raised = "#2d3437";
    border = "#3b4448";
    foreground = "#dadada";
    muted = "#9aa3a5";
    focus = "#67b0e8";
    cursor = "#dadada";
    black = "#232a2d";
    # Monochrome palette - red/yellow only for errors/warnings
    red = "#e57474";
    green = "#8ccf7e";
    yellow = "#e5c76b";
    blue = "#67b0e8";
    magenta = "#9aa3a5";
    cyan = "#9aa3a5";
    white = "#dadada";
    brightBlack = "#2d3437";
    brightRed = "#e57474";
    brightGreen = "#8ccf7e";
    brightYellow = "#e5c76b";
    brightBlue = "#67b0e8";
    brightMagenta = "#9aa3a5";
    brightCyan = "#9aa3a5";
    brightWhite = "#dadada";

    # New light background for waybar
    waybarbg = "#232a2d";
  };
}
