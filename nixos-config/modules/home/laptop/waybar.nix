# nixos-config/modules/home/laptop/waybar.nix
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
  # Waybar configuration
  programs.waybar = {
    enable = true;
    package = pkgs.waybar;
  };

  # Waybar configuration files
  xdg.configFile = {
    # Waybar config file
    "waybar/config".text = ''
      {
          "layer": "top",
          "position": "top",
          "height": 24,
          "spacing": 0,
          "margin-top": 0,
          "margin-bottom": 0,
          "margin-left": 0,
          "margin-right": 0,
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
                  "custom/battery",
                  "custom/split",
                  "network",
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
              "format": "gentoo",
              "tooltip": false
          },
          "cpu": {
              "interval": 2,
              "format": "󰘚 {usage}%",
              "max-length": 10,
              "on-click": "alacritty -e htop"
          },
          "memory": {
              "interval": 5,
              "format": "󰍛 {percentage}%",
              "max-length": 10,
              "on-click": "alacritty -e htop"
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
                  "default": "music"
              },
              "on-click": "playerctl play-pause",
              "on-scroll-up": "playerctl previous",
              "on-scroll-down": "playerctl next",
              "status-icons": {
                  "paused": "paused",
                  "playing": "playing"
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
          "custom/battery": {
              "exec": "~/.local/bin/dual-battery-status.sh status",
              "return-type": "json",
              "interval": 10,
              "on-click": "~/.local/bin/dual-battery-status.sh click"
          },
          "network": {
              "format-wifi": "  {essid}",
              "format-ethernet": "󰈀 {ipaddr}",
              "format-linked": "󰈀 {ifname} (No IP)",
              "format-disconnected": "󰖪 Disconnected",
              "format-alt": "󱘖 {bandwidthUpBytes} 󱘎 {bandwidthDownBytes}",
              "tooltip-format": "{ifname}: {ipaddr}/{cidr}",
              "on-click": "nm-connection-editor"
          },
          "hyprland/language": {
              "format": "󰌌 {}",
              "keyboard-name": "at-translated-set-2-keyboard",
              "format-en": "QWERTY",
              "format-us": "QWERTY",
              "format-en-dvorak": "DVORAK"
          },
          "clock": {
              "interval": 1,
              "format": "󰥔 {:%H:%M:%S}",
              "format-alt": "󰃭 {:%Y-%m-%d}",
              "tooltip-format": "<tt><small>{calendar}</small></tt>",
              "calendar": {
                  "mode": "month",
                  "mode-mon-col": 3,
                  "weeks-pos": "right",
                  "on-scroll": 1,
                  "on-click-right": "mode",
                  "format": {
                      "months": "<span color='${colors.brightWhite}'><b>{}</b></span>",
                      "days": "<span color='${colors.foreground}'><b>{}</b></span>",
                      "weeks": "<span color='${colors.muted}'><b>W{}</b></span>",
                      "weekdays": "<span color='${colors.yellow}'><b>{}</b></span>",
                      "today": "<span color='${colors.brightRed}'><b><u>{}</u></b></span>"
                  }
              }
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

    # Waybar CSS with battery styling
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
    libnotify
    networkmanagerapplet
  ];

  # Install dual battery status script
  home.file.".local/bin/dual-battery-status.sh" = {
    executable = true;
    text = ''
      #!/usr/bin/env bash

      # Custom battery script for dual battery ThinkPad T470
      # Shows average charge and handles detailed status

      get_battery_info() {
          local bat=$1
          local bat_path="/sys/class/power_supply/$bat"

          if [[ ! -d "$bat_path" ]]; then
              echo "0 Unknown Unknown"
              return
          fi

          local capacity=$(cat "$bat_path/capacity" 2>/dev/null || echo "0")
          local status=$(cat "$bat_path/status" 2>/dev/null || echo "Unknown")
          local condition=$(cat "$bat_path/cycle_count" 2>/dev/null || echo "Unknown")

          echo "$capacity $status $condition"
      }

      get_combined_status() {
          # Get info for both batteries
          local bat0_info=($(get_battery_info "BAT0"))
          local bat1_info=($(get_battery_info "BAT1"))

          local bat0_capacity=''${bat0_info[0]}
          local bat0_status=''${bat0_info[1]}

          local bat1_capacity=''${bat1_info[0]}
          local bat1_status=''${bat1_info[1]}

          # Calculate average capacity
          local avg_capacity=$(( (bat0_capacity + bat1_capacity) / 2 ))

          # Determine overall status
          local overall_status="Discharging"
          if [[ "$bat0_status" == "Charging" || "$bat1_status" == "Charging" ]]; then
              overall_status="Charging"
          elif [[ "$bat0_status" == "Full" && "$bat1_status" == "Full" ]]; then
              overall_status="Full"
          elif [[ "$bat0_status" == "Not charging" || "$bat1_status" == "Not charging" ]]; then
              overall_status="Not charging"
          fi

          # Determine icon based on average capacity and status
          local icon=""
          if [[ "$overall_status" == "Charging" ]]; then
              icon="󰂄"
          elif [[ "$overall_status" == "Full" ]]; then
              icon="󰁹"
          elif [[ $avg_capacity -ge 90 ]]; then
              icon="󰂂"
          elif [[ $avg_capacity -ge 80 ]]; then
              icon="󰂁"
          elif [[ $avg_capacity -ge 70 ]]; then
              icon="󰂀"
          elif [[ $avg_capacity -ge 60 ]]; then
              icon="󰁿"
          elif [[ $avg_capacity -ge 50 ]]; then
              icon="󰁾"
          elif [[ $avg_capacity -ge 40 ]]; then
              icon="󰁽"
          elif [[ $avg_capacity -ge 30 ]]; then
              icon="󰁼"
          elif [[ $avg_capacity -ge 20 ]]; then
              icon="󰁻"
          elif [[ $avg_capacity -ge 10 ]]; then
              icon="󰁺"
          else
              icon="󰂎"
          fi

          echo "{\"text\":\"$icon $avg_capacity%\",\"tooltip\":\"BAT0: $bat0_capacity% ($bat0_status)\\nBAT1: $bat1_capacity% ($bat1_status)\\nAverage: $avg_capacity%\",\"class\":\"$overall_status\",\"percentage\":$avg_capacity}"
      }

      show_detailed_status() {
          # Get detailed info for both batteries
          local bat0_info=($(get_battery_info "BAT0"))
          local bat1_info=($(get_battery_info "BAT1"))

          local bat0_capacity=''${bat0_info[0]}
          local bat0_status=''${bat0_info[1]}
          local bat0_cycles=''${bat0_info[2]}

          local bat1_capacity=''${bat1_info[0]}
          local bat1_status=''${bat1_info[1]}
          local bat1_cycles=''${bat1_info[2]}

          # Get additional info
          local bat0_voltage=$(cat "/sys/class/power_supply/BAT0/voltage_now" 2>/dev/null | awk '{print $1/1000000 "V"}' || echo "Unknown")
          local bat1_voltage=$(cat "/sys/class/power_supply/BAT1/voltage_now" 2>/dev/null | awk '{print $1/1000000 "V"}' || echo "Unknown")

          local bat0_energy=$(cat "/sys/class/power_supply/BAT0/energy_now" 2>/dev/null | awk '{print $1/1000000 "Wh"}' || echo "Unknown")
          local bat1_energy=$(cat "/sys/class/power_supply/BAT1/energy_now" 2>/dev/null | awk '{print $1/1000000 "Wh"}' || echo "Unknown")

          local avg_capacity=$(( (bat0_capacity + bat1_capacity) / 2 ))

          # Create notification
          local message="🔋 Battery Status Report

      📊 Overall Average: ''${avg_capacity}%

      🔋 BAT0 (Internal):
         • Charge: ''${bat0_capacity}%
         • Status: ''${bat0_status}
         • Voltage: ''${bat0_voltage}
         • Energy: ''${bat0_energy}
         • Cycles: ''${bat0_cycles}

      🔋 BAT1 (External):
         • Charge: ''${bat1_capacity}%
         • Status: ''${bat1_status}
         • Voltage: ''${bat1_voltage}
         • Energy: ''${bat1_energy}
         • Cycles: ''${bat1_cycles}"

          # Send notification
          ${pkgs.libnotify}/bin/notify-send "Battery Status" "$message" -t 8000 -i battery
      }

      # Main logic
      case "''${1:-status}" in
          "status")
              get_combined_status
              ;;
          "detailed"|"click")
              show_detailed_status
              ;;
          *)
              get_combined_status
              ;;
      esac
    '';
  };
}
