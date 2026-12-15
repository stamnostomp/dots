# modules/home/laptop/hyprland-standalone.nix
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  # Import colors from the theme module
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
  # Enable Hyprland (laptop-optimized version)
  wayland.windowManager.hyprland = {
    enable = true;
    # Lua config (hyprlang is deprecated since Hyprland 0.55).
    # Generates $XDG_CONFIG_HOME/hypr/hyprland.lua.
    configType = "lua";
    # UWSM owns the graphical session; disable HM systemd integration.
    systemd.enable = false;
    portalPackage = null;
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

      # Laptop monitor configuration
      monitor = [
        {
          output = "eDP-1";
          mode = "1920x1080@60";
          position = "0x0";
          scale = 1;
        } # Internal laptop display
        {
          output = "";
          mode = "preferred";
          position = "auto";
          scale = 1;
        } # External displays (auto-detect)
      ];

      # Environment variables (shared with desktop; see ../shared/hyprland-common.nix)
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
                hl.exec_cmd("dunst")
                hl.exec_cmd("hyprpaper")
                hl.exec_cmd("nm-applet --indicator")
                hl.exec_cmd("blueman-applet")
                hl.exec_cmd("kdeconnect-app")
                hl.exec_cmd("hypridle")
              end
            '')
          ];
        }
      ];

      # Plain config categories (hl.config({...})).
      config = {
        # Input configuration (laptop-specific)
        input = {
          kb_layout = "us,us";
          kb_variant = ",dvorak";
          kb_model = "";
          kb_options = "";
          kb_rules = "";
          follow_mouse = 1;
          # Raw input for gaming: no acceleration
          accel_profile = "flat";
          force_no_accel = true;
          sensitivity = 0.0;

          touchpad = {
            natural_scroll = true;
            tap_to_click = true;
            middle_button_emulation = true;
            scroll_factor = 0.8;
          };
        };

        # Battery-optimized appearance settings
        general = {
          gaps_in = 3; # Smaller gaps to save screen space
          gaps_out = 5;
          border_size = 2; # Thinner borders
          col = {
            active_border = "rgb(6cbfbf)";
            inactive_border = "rgb(b3b9b8)";
          };
          layout = "dwindle";
          resize_on_border = true;
        };

        # Battery-optimized decoration settings
        decoration = {
          rounding = 0; # No rounding to save GPU cycles
          active_opacity = 1.0;
          inactive_opacity = 1.0;

          blur = {
            enabled = false; # Disable blur to save battery
          };

          ###drop_shadow = false; # Disable shadows to save battery
        };

        # Battery-optimized animation settings
        animations = {
          enabled = true;
        };

        # Layout settings optimized for laptop screens
        dwindle = {
          preserve_split = true;
          smart_split = true;
          smart_resizing = true;
        };

        # Better battery life settings
        misc = {
          disable_hyprland_logo = true;
          disable_splash_rendering = true;
          force_default_wallpaper = 0;
          disable_autoreload = true; # Disable config auto-reload to save resources
          mouse_move_enables_dpms = true; # Wake screens on mouse movement
          key_press_enables_dpms = true; # Wake screens on key press
        };
      };

      # Device-specific settings
      device = [
        {
          name = "tpps/2-ibm-trackpoint";
          sensitivity = 0.5;
          accel_profile = "flat";
        }
        {
          name = "synaptics-tm2964-001";
          natural_scroll = true;
          tap_to_click = true;
          middle_button_emulation = true;
          scroll_factor = 0.8;
        }
      ];

      # Gestures
      # Window rules (shared with desktop; see ../shared/hyprland-common.nix)
      window_rule = common.window_rule;

      # Keybindings: shared common binds + machine-only binds below.
      bind =
        (common.binds {
          emacsCmd = "${pkgs.emacs-pgtk}/bin/emacsclient -c -a ${pkgs.emacs-pgtk}/bin/emacs";
          browserCmd = "firefox";
          keyboardLayout = "at-translated-set-2-keyboard";
          micMuteCmd = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle && ~/.local/bin/mic-notify.sh";
          brightnessUpCmd = "brightnessctl set +5% && ~/.local/bin/brightness-notify.sh";
          brightnessDownCmd = "brightnessctl set 5%- && ~/.local/bin/brightness-notify.sh";
        })
        ++ [
          # Battery status
          {
            _args = [
              (lua ''mod .. " + SHIFT + b"'')
              (lua ''hl.dsp.exec_cmd("~/.local/bin/battery-status.sh")'')
            ];
          }

          # Dock detection
          {
            _args = [
              (lua ''mod .. " + d"'')
              (lua ''hl.dsp.exec_cmd("~/.local/bin/dock-handler.sh")'')
            ];
          }

          # Function keys (ThinkPad specific)
          {
            _args = [
              "XF86Display"
              (lua ''hl.dsp.exec_cmd("wdisplays")'')
            ];
          }
          {
            _args = [
              "XF86WLAN"
              (lua ''hl.dsp.exec_cmd("~/.local/bin/toggle-wireless.sh")'')
            ];
          }
          {
            _args = [
              "XF86NotificationCenter"
              (lua ''hl.dsp.exec_cmd("dunstctl history-pop")'')
            ];
          }
          {
            _args = [
              "XF86WebCam"
              (lua ''hl.dsp.exec_cmd([[grim -g "$(slurp)" - | wl-copy]])'')
            ];
          }
        ];
    };
  };

  # Laptop-specific configuration files
  xdg.configFile = {
    # Hyprcursor configuration
    "hyprcursor/hyprcursor.toml".text = ''
      theme = "${cursorTheme.name}"
      size = ${toString cursorTheme.size}
    '';

    # Hyprpaper config with minimal resource usage
    "hypr/hyprpaper.conf".text = ''
      preload = ~/.config/hypr/wallpaper-minimal.png
      wallpaper = eDP-1,~/.config/hypr/wallpaper-minimal.png
      ipc = off
      splash = false
    '';

    # Hypridle configuration for power management
    "hypr/hypridle.conf".text = ''
      general {
        lock_cmd = ${pkgs.swaylock}/bin/swaylock -f -c 000000
        unlock_cmd = pkill -USR1 swaylock
        before_sleep_cmd = ${pkgs.swaylock}/bin/swaylock -f -c 000000
        after_sleep_cmd = ${pkgs.hyprland}/bin/hyprctl dispatch dpms on
      }

      listener {
        timeout = 300          # 5 min
        on-timeout = ${pkgs.swaylock}/bin/swaylock -f -c 000000
      }

      listener {
        timeout = 600          # 10 min
        on-timeout = ${pkgs.hyprland}/bin/hyprctl dispatch dpms off
      }

      listener {
        timeout = 900          # 15 min
        on-timeout = systemctl suspend
      }
    '';
  };

  # Create a minimal wallpaper to save resources
  home.activation.generateMinimalWallpaper = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p ~/.config/hypr
    ${pkgs.imagemagick}/bin/magick -size 1920x1080 "xc:${colors.background}" ~/.config/hypr/wallpaper-minimal.png
  '';

  # Add required packages for laptop Hyprland
  home.packages = with pkgs; [
    # Cursor packages
    hyprcursor
    apple-cursor

    # Wayland utilities
    hyprpaper
    hypridle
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

    # Display management
    wdisplays

    # Audio utilities
    pulsemixer

    # Power management utilities
    acpi
  ];
}
