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
in
{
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
          "modules-left": [
              "group/utilities",
              "group/workspaces",
              "group/music"
          ],
          "modules-center": [
              "group/windows"
          ],
          "modules-right": [
              "group/cpuram",
              "group/system",
              "group/tray-box"
          ],
          "group/utilities": {
              "orientation": "horizontal",
              "modules": [
                  "custom/openbracket",
                  "custom/gentoo",
                  "custom/closebracket"
              ]
          },
          "group/workspaces": {
              "orientation": "horizontal",
              "modules": [
                  "custom/openbracket",
                  "hyprland/workspaces",
                  "custom/closebracket"
              ]
          },
          "group/music": {
              "orientation": "horizontal",
              "modules": [
                  "custom/openbracket",
                  "mpris",
                  "custom/closebracket"
              ]
          },
          "group/windows": {
              "orientation": "horizontal",
              "modules": [
                  "custom/openbracket",
                  "hyprland/window",
                  "custom/closebracket"
              ]
          },
          "group/cpuram": {
              "orientation": "horizontal",
              "modules": [
                  "custom/openbracket",
                  "cpu",
                  "custom/split",
                  "memory",
                  "custom/closebracket"
              ]
          },
          "group/system": {
              "orientation": "horizontal",
              "modules": [
                  "custom/openbracket",
                  "clock",
                  "custom/split",
                  "pulseaudio",
                  "custom/split",
                  "disk",
                  "custom/split",
                  "hyprland/language",
                  "custom/closebracket"
              ]
          },
          "group/tray-box": {
              "orientation": "horizontal",
              "modules": [
                  "custom/openbracket",
                  "tray",
                  "custom/closebracket"
              ]
          },
          "custom/openbracket": {
              "format": "[",
              "tooltip": false
          },
          "custom/closebracket": {
              "format": "]",
              "tooltip": false
          },
          "custom/split": {
              "format": "|",
              "tooltip": false
          },
          "custom/gentoo": {
              "format": "/gentoo",
              "tooltip": false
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
              "player-icons": {
                  "default": ""
              },
              "on-click": "playerctl play-pause",
              "on-scroll-up": "playerctl previous",
              "on-scroll-down": "playerctl next",
              "status-icons": {
                  "paused": "",
                  "playing": ""
              }
          },
          "pulseaudio": {
              "format": "{icon} {volume}%",
              "format-muted": "󰝟 Muted",
              "format-icons": {
                  "default": [
                      "󰕿",
                      "󰖀",
                      "󰕾"
                  ],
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
          "tray": {
              "icon-size": 18,
              "spacing": 10
          }
      }
    '';

    # Waybar CSS remains the same (truncated for brevity)
    "waybar/style.css".text = ''
      @define-color bg ${colors.background};
      @define-color text ${colors.foreground};
      @define-color focused ${colors.focus};
      @define-color urgent ${colors.red};

      * {
          font-family: ${colorsDef.font};
          font-size: 15px;
          border: none;
          border-radius: 0;
          font-weight: normal;
      }

      window#waybar,
      .modules-left,
      .modules-center,
      .modules-right {
          background-color: @bg;
          color: @text;
          border-top: 1px solid @text;
      }

      #custom-openbracket,
      #custom-closebracket,
      #custom-split,
      #custom-gentoo,
      #workspaces,
      #window,
      #mpris,
      #cpu,
      #memory,
      #disk,
      #pulseaudio,
      #custom-battery,
      #network,
      #language,
      #clock,
      #tray {
          background-color: @bg;
          color: @text;
          padding: 0 5px;
      }

      #group-utilities,
      #group-workspaces,
      #group-music,
      #group-windows,
      #group-cpuram,
      #group-system,
      #group-tray-box {
          padding: 0 7px;
      }

      #custom-openbracket,
      #custom-closebracket {
          margin: 0 5px;
      }

      #workspaces button {
          padding: 0 5px;
          background: transparent;
          color: @text;
          border-radius: 0;
      }

      #workspaces button.active {
          color: @focused;
          font-weight: bold;
      }

      #workspaces button.urgent {
          color: @urgent;
      }

      #custom-battery.warning,
      #custom-battery.critical,
      #network.disconnected,
      #pulseaudio.muted {
          color: @urgent;
          animation-name: blink;
          animation-duration: 1s;
          animation-timing-function: linear;
          animation-iteration-count: infinite;
          animation-direction: alternate;
      }

      @keyframes blink {
          to {
              color: ${colors.background};
              background-color: ${colors.red};
          }
      }

      tooltip {
          background-color: @bg;
          color: @text;
          border: 1px solid @text;
      }

      tooltip label {
          color: @text;
      }
    '';
  };

  # Add required packages for Waybar
  home.packages = with pkgs; [
    waybar
  ];
}
