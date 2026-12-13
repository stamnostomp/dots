# modules/home/desktop/waybar.nix
{
  config,
  lib,
  pkgs,
  ...
}:

let
  # Import colors from the theme module
  colorsDef = import ../../../modules/theme-colors.nix;
  colors = colorsDef.colors;
  # hex color + alpha -> rgba() CSS color
  hexA =
    hex: a:
    let
      r = builtins.substring 1 2 hex;
      g = builtins.substring 3 2 hex;
      b = builtins.substring 5 2 hex;
      hexValue = {
        "0" = 0;
        "1" = 1;
        "2" = 2;
        "3" = 3;
        "4" = 4;
        "5" = 5;
        "6" = 6;
        "7" = 7;
        "8" = 8;
        "9" = 9;
        "a" = 10;
        "b" = 11;
        "c" = 12;
        "d" = 13;
        "e" = 14;
        "f" = 15;
      };
      toDec =
        h:
        hexValue.${builtins.substring 0 1 (lib.toLower h)} * 16
        + hexValue.${builtins.substring 1 1 (lib.toLower h)};
    in
    "rgba(${toString (toDec r)}, ${toString (toDec g)}, ${toString (toDec b)}, ${toString a})";
in
{
  # Waybar configuration
  # NOTE: enable controlled via mkDefault in desktop/default.nix:29
  # (custom.desktop.enableHyprlandConfig). Keep package here only;
  # plain `enable = true` conflicted with the mkDefault pattern.
  programs.waybar = {
    package = pkgs.waybar;
  };

  # Waybar configuration files
  xdg.configFile = {
    # Waybar config file
    "waybar/config".text = ''
      {
          "layer": "top",
          "position": "top",
          "height": 28,
          "spacing": 0,
          "margin-top": 8,
          "margin-bottom": 0,
          "margin-left": 8,
          "margin-right": 8,

          "modules-left": ["custom/space", "custom/left", "hyprland/workspaces", "custom/right"],
          "modules-center": ["custom/left", "hyprland/window", "custom/right"],
          "modules-right": [
              "custom/left", "cpu", "custom/right", "custom/space",
              "custom/left", "memory", "custom/right", "custom/space",
              "custom/left", "disk", "custom/right", "custom/space",
              "custom/left", "mpris", "custom/right", "custom/space",
              "custom/left", "pulseaudio", "custom/right", "custom/space",
              "custom/left", "hyprland/language", "custom/right", "custom/space",
              "custom/left", "clock", "custom/right", "custom/space",
              "tray"
          ],

          "hyprland/workspaces": {
              "format": "{icon}",
              "on-click": "activate",
              "all-outputs": false,
              "format-icons": {
                  "1": "1",
                  "2": "2",
                  "3": "3",
                  "4": "4",
                  "5": "5",
                  "6": "6",
                  "7": "7",
                  "8": "8",
                  "9": "9",
                  "10": "10",
                  "default": "○"
              },
              "persistent-workspaces": {
                  "1": [],
                  "2": [],
                  "3": [],
                  "4": [],
                  "5": [],
                  "6": [],
                  "7": [],
                  "8": [],
                  "9": [],
                  "10": []
              }
          },

          "hyprland/window": {
              "format": "{}",
              "max-length": 50,
              "separate-outputs": true
          },

          "cpu": {
              "interval": 2,
              "format": "󰘚 {usage}%",
              "max-length": 10
          },

          "memory": {
              "interval": 5,
              "format": "󰍛 {percentage}%",
              "max-length": 10
          },

          "disk": {
              "interval": 30,
              "format": "󰋊 {percentage_used}%",
              "path": "/"
          },

          "mpris": {
              "format": "{player-icon} {title} - {artist}",
              "format-paused": "{status-icon} <i>{title}</i>",
              "player-icons": { "default": "" },
              "on-click": "playerctl play-pause",
              "on-scroll-up": "playerctl previous",
              "on-scroll-down": "playerctl next",
              "status-icons": { "paused": "", "playing": "" }
          },

          "pulseaudio": {
              "format": "{icon} {volume}%",
              "format-muted": "󰝟 Muted",
              "format-icons": {
                  "default": ["󰕿", "󰖀", "󰕾"],
                  "headphone": "󰋋"
              },
              "on-click": "alacritty -e pulsemixer"
          },

          "hyprland/language": {
              "format": "󰌌 {}",
              "format-en": "QWERTY",
              "format-us": "QWERTY",
              "format-en-dvorak": "DVORAK"
          },

          "clock": {
              "interval": 1,
              "format": "󰥔 {:%H:%M:%S}",
              "format-alt": "󰃭 {:%Y-%m-%d}"
          },

          "tray": {
              "icon-size": 18,
              "spacing": 10
          },

          "custom/left": {
              "format": ""
          },

          "custom/right": {
              "format": ""
          },

          "custom/space": {
              "format": " "
          }
      }
    '';

    # Waybar CSS remains the same (truncated for brevity)
    "waybar/style.css".text = ''
      * {
          font-family: ${colorsDef.font};
          font-size: 13px;
          border: none;
      }

      /* Floating monochrome island */
      window#waybar {
          background-color: ${hexA colors.background 0.82};
          color: ${colors.foreground};
          border: 1px solid ${colors.border};
          border-radius: 12px;
      }

      #workspaces {
          background-color: ${colors.surface};
          border-radius: 8px;
          padding: 0 6px;
          margin: 3px;
      }

      #workspaces button {
          padding: 0 6px;
          background: transparent;
          color: ${colors.muted};
          border-radius: 6px;
      }

      #workspaces button.active {
          background-color: ${colors.raised};
          color: ${colors.foreground};
          border-bottom: 2px solid ${colors.foreground};
      }

      #workspaces button:hover {
          background: ${hexA colors.raised 0.6};
      }

      #window {
          padding: 0 10px;
          color: ${colors.foreground};
      }

      #cpu, #memory, #disk, #pulseaudio, #language, #clock {
          padding: 0 10px;
          color: ${colors.muted};
      }

      #cpu { color: ${colors.foreground}; }
      #pulseaudio.muted { color: ${colors.muted}; }

      #tray {
          padding: 0 8px;
      }

      #custom-left, #custom-right {
          font-size: 18px;
          color: ${colors.muted};
          background-color: transparent;
          margin: 0;
          padding: 0 2px;
      }

      #custom-space {
          color: ${colors.muted};
      }
    '';
  };

  # Add required packages for Waybar
  home.packages = with pkgs; [
    waybar
  ];
}
