# modules/home/desktop/hyprland.nix
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  # Import colors from the theme module
  # FIXED: Direct import that avoids relative path issues
  colorsDef = import ../../../modules/theme-colors.nix;
  colors = colorsDef.colors;

  # Cursor theme from the central theme module
  cursorTheme = colorsDef.cursor;

  lua = lib.generators.mkLuaInline;

  # Shared env/window rules/keybinds (modules/home/shared/hyprland-common.nix)
  common = import ../shared/hyprland-common.nix {
    inherit config cursorTheme lua;
  };
in
{
  # Enable Hyprland
  wayland.windowManager.hyprland = {
    enable = true;
    # Use system portals (xdg-desktop-portal-hyprland + hyprland-remote-portal
    # from modules/system/desktops/hyprland.nix) instead of HM's portal
    # wrapper, which hides system portals and breaks KDE Connect remote input.
    portalPackage = null;
    # Lua config (hyprlang is deprecated since Hyprland 0.55).
    # Generates $XDG_CONFIG_HOME/hypr/hyprland.lua.
    configType = "lua";
    # UWSM (programs.hyprland.withUWSM) owns the systemd graphical session and
    # environment import, so disable HM's own systemd integration to avoid
    # double-starting graphical-session.target.
    systemd.enable = false;
    xwayland.enable = true;
    # Each settings attribute maps to an hl.<name>(...) call in hyprland.lua.
    # See https://wiki.hypr.land/Configuring/Start/ and the
    # home-manager hyprland module docs for the mapping rules.
    settings = {
      # Lua variable for the modifier key, referenced as `mod .. " + ..."`
      # in keybinds below (replaces hyprlang `$mod`).
      mod = {
        _var = "SUPER";
      };

      # Monitor configuration with the fixed positioning
      monitor = [
        #",DP-1,3440x1440@144,1080x0,1"
        #{ output = "DP-1"; mode = "3440x1440@144"; position = "1080x0"; scale = 1; }
        # "HDMI-A-1,1920x1080@75, 0x0 ,1"
        #{ output = "HDMI-A-1"; mode = "1920x1080@75"; position = "0x0"; scale = 1; }
        {
          output = "";
          mode = "preferred";
          position = "auto";
          scale = 1;
        } # External displays (auto-detect)
      ];

      # Environment variables (shared with laptop; see ../shared/hyprland-common.nix)
      env = common.env;

      # Startup applications (exec-once equivalent: runs once at startup,
      # not on every `hyprctl reload`, matching previous behavior).
      on = [
        {
          _args = [
            "hyprland.start"
            (lua ''
              function()
                hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
                hl.exec_cmd("hyprcursor")
                hl.exec_cmd("hyprctl setcursor ${cursorTheme.name} ${toString cursorTheme.size}")
                hl.exec_cmd("waybar")
                hl.exec_cmd("hyprpaper")
                hl.exec_cmd("nm-applet --indicator")
                hl.exec_cmd("blueman-applet")
              end
            '')
          ];
        }
      ];

      # Plain config categories (hl.config({...})).
      config = {
        # Input configuration
        input = {
          kb_layout = "us,us";
          kb_variant = ",dvorak";
          kb_model = "";
          kb_options = "";
          kb_rules = "";
          resolve_binds_by_sym = true;
          follow_mouse = 1;
          # Raw input for gaming: no acceleration
          accel_profile = "flat";
          force_no_accel = true;
          sensitivity = 0.0;
          touchpad = {
            natural_scroll = false;
          };
        };

        # Appearance
        general = {
          gaps_in = 5;
          gaps_out = 10;
          border_size = 3;
          col = {
            # Opaque rgb (Hyprland 0.55+ Lua col.active_border rejects rgba hex)
            active_border = "rgb(6cbfbf)";
            inactive_border = "rgb(b3b9b8)";
          };
          layout = "dwindle";
          resize_on_border = true;
        };

        # Decoration settings
        decoration = {
          rounding = 0;
          active_opacity = 1.0;
          inactive_opacity = 1.0;
        };

        # Master animation switch (curves and per-leaf animations
        # are top-level hl.curve / hl.animation calls below).
        animations = {
          enabled = true;
        };

        # Layout settings
        dwindle = {
          preserve_split = true;
        };

        # Gestures

        # Additional settings
        misc = {
          disable_hyprland_logo = true;
          disable_splash_rendering = true;
          force_default_wallpaper = 0;
        };
      };

      # Animation curve (was: bezier = myBezier, 0.05, 0.9, 0.1, 1.05).
      curve = {
        _args = [
          "myBezier"
          {
            type = "bezier";
            points = [
              [
                0.05
                0.9
              ]
              [
                0.1
                1.05
              ]
            ];
          }
        ];
      };

      # Per-leaf animations (was: animation = windows, 1, 7, myBezier ...).
      animation = [
        {
          leaf = "windows";
          enabled = true;
          speed = 7;
          bezier = "myBezier";
        }
        {
          leaf = "windowsOut";
          enabled = true;
          speed = 7;
          bezier = "default";
          style = "popin 80%";
        }
        {
          leaf = "border";
          enabled = true;
          speed = 10;
          bezier = "default";
        }
        {
          leaf = "fade";
          enabled = true;
          speed = 7;
          bezier = "default";
        }
        {
          leaf = "workspaces";
          enabled = true;
          speed = 6;
          bezier = "default";
        }
      ];

      # Window rules (shared with laptop; see ../shared/hyprland-common.nix)
      window_rule = common.window_rule;

      # Keybindings: shared common binds + machine-only binds below.
      bind =
        (common.binds {
          emacsCmd = "emacsclient -c";
          browserCmd = "zen-beta";
          keyboardLayout = "all";
          micMuteCmd = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
          brightnessUpCmd = "brightnessctl set +10%";
          brightnessDownCmd = "brightnessctl set 10%-";
        })
        ++ [
          # Power menu
          {
            _args = [
              (lua ''mod .. " + SHIFT + p"'')
              (lua ''hl.dsp.exec_cmd("wlogout")'')
            ];
          }

          # Waybar reload
          {
            _args = [
              (lua ''mod .. " + SHIFT + w"'')
              (lua ''hl.dsp.exec_cmd("killall waybar && waybar &")'')
            ];
          }
          {
            _args = [
              (lua ''mod .. " + SHIFT + t"'')
              (lua ''hl.dsp.layout("togglesplit")'')
            ];
          }

          # Move floating windows with arrow keys
          {
            _args = [
              (lua ''mod .. " + Left"'')
              (lua "hl.dsp.window.move({ x = -20, y = 0, relative = true })")
            ];
          }
          {
            _args = [
              (lua ''mod .. " + Down"'')
              (lua "hl.dsp.window.move({ x = 0, y = 20, relative = true })")
            ];
          }
          {
            _args = [
              (lua ''mod .. " + Up"'')
              (lua "hl.dsp.window.move({ x = 0, y = -20, relative = true })")
            ];
          }
          {
            _args = [
              (lua ''mod .. " + Right"'')
              (lua "hl.dsp.window.move({ x = 20, y = 0, relative = true })")
            ];
          }

          # Keyboard layout switching
          {
            _args = [
              "ALT + d"
              (lua ''hl.dsp.exec_cmd("hyprctl switchxkblayout all 1")'')
            ];
          }
          {
            _args = [
              "ALT + u"
              (lua ''hl.dsp.exec_cmd("hyprctl switchxkblayout all 0")'')
            ];
          }
        ];
    };

    # Opaque border colors (kept last, matching the previous hyprlang order
    # where this block overrode the rgba values in settings above).
    extraConfig = ''
      hl.config({
        general = {
          col = {
            active_border = "rgb(6cbfbf)",
            inactive_border = "rgb(b3b9b8)",
          },
        },
      })
    '';
  };

  # Set up configuration files for Hyprland
  xdg.configFile = {
    # Hyprcursor configuration
    "hyprcursor/hyprcursor.toml".text = ''
      theme = "${cursorTheme.name}"
      size = ${toString cursorTheme.size}
    '';

    # Hyprpaper config
    "hypr/hyprpaper.conf".text = ''
      preload = ~/.config/hypr/wallpaper.png
      wallpaper = DP-1,~/.config/hypr/wallpaper.png
      wallpaper = HDMI-A-1,~/.config/hypr/wallpaper.png
      splash = false
    '';

    # Additional Hyprland config for cursor
    "hypr/cursor.conf".text = ''
      env = XCURSOR_SIZE,${toString cursorTheme.size}
      env = XCURSOR_THEME,${cursorTheme.name}
    '';
  };

  # Create a direct script to fix cursor on hyprland startup
  home.file.".local/bin/fix-cursor.sh" = {
    executable = true;
    text = ''
      #!/usr/bin/env bash

      # Set cursor theme
      export XCURSOR_THEME="${cursorTheme.name}"
      export XCURSOR_SIZE="${toString cursorTheme.size}"

      # Find cursor theme in nix store
      CURSOR_THEME_PATH=$(find /nix/store -name "${cursorTheme.name}" -type d -path "*/share/icons/*" | grep -v "\.icons" | head -n 1)

      # Create symlinks if not already exist
      if [ -n "$CURSOR_THEME_PATH" ]; then
        mkdir -p $HOME/.icons
        mkdir -p $HOME/.local/share/icons
        ln -sf $CURSOR_THEME_PATH $HOME/.icons/
        ln -sf $CURSOR_THEME_PATH $HOME/.local/share/icons/
      else
        # Fallback to package
        ln -sf ${pkgs.apple-cursor}/share/icons/${cursorTheme.name} $HOME/.icons/
        ln -sf ${pkgs.apple-cursor}/share/icons/${cursorTheme.name} $HOME/.local/share/icons/
      fi

      # Set cursor with hyprctl
      hyprctl setcursor "${cursorTheme.name}" "${toString cursorTheme.size}"

      # Update Hyprland config
      echo "env = XCURSOR_SIZE,${toString cursorTheme.size}" > $HOME/.config/hypr/cursor.conf
      echo "env = XCURSOR_THEME,${cursorTheme.name}" >> $HOME/.config/hypr/cursor.conf
    '';
  };

  # Add required packages for Hyprland
  home.packages = with pkgs; [
    # Cursor packages
    hyprcursor
    apple-cursor

    # Wayland utilities
    hyprpaper
    wl-clipboard
    grim
    slurp
    grimblast
    wlr-randr
    wlogout
    swaylock-effects

    # Screen brightness
    brightnessctl

    # System tray applications
    networkmanagerapplet
    blueman

    # Keyring for secrets management
    gnome-keyring

    # XDG portal
    xdg-desktop-portal-hyprland
  ];
}
