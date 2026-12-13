# modules/home/shared/hyprland-common.nix
# Shared Hyprland settings fragments for the desktop and laptop home
# modules. Only verified-common content lives here: env, window rules,
# and keybinds. Machine-specific sections (monitor, config/input,
# config/general, decoration, animations, startup `on`) stay in the
# per-machine modules.
#
# Usage:
#   let
#     common = import ../shared/hyprland-common.nix {
#       inherit config cursorTheme lua;
#     };
#   in
#   {
#     wayland.windowManager.hyprland.settings = {
#       env = common.env;
#       window_rule = common.window_rule;
#       bind = common.binds {
#         inherit emacsCmd browserCmd keyboardLayout;
#       } ++ [ ...machine-specific binds... ];
#     };
#   }
{
  config,
  cursorTheme,
  lua,
}:

{
  # Shared environment variables (identical on desktop and laptop;
  # the desktop's duplicated trailing WLR_NO_HARDWARE_CURSORS entry
  # is dropped).
  env = [
    {
      _args = [
        "XCURSOR_SIZE"
        "${toString cursorTheme.size}"
      ];
    }
    {
      _args = [
        "XCURSOR_THEME"
        cursorTheme.name
      ];
    }
    {
      _args = [
        "WLR_NO_HARDWARE_CURSORS"
        "1"
      ];
    } # Needed for NVIDIA
    {
      _args = [
        "GTK_THEME"
        "Breeze-Dark"
      ];
    } # Set GTK theme
    {
      _args = [
        "GTK2_RC_FILES"
        "${config.xdg.configHome}/gtk-2.0/gtkrc:${config.home.homeDirectory}/.gtkrc-2.0"
      ];
    }
    {
      _args = [
        "XDG_DATA_DIRS"
        # Same value as before; $XDG_DATA_DIRS is expanded via Lua
        # instead of relying on hyprlang variable expansion.
        (lua ''"${config.home.profileDirectory}/share:" .. (os.getenv("XDG_DATA_DIRS") or "")'')
      ];
    }
    {
      _args = [
        "QT_QPA_PLATFORMTHEME"
        "gtk3"
      ];
    }
  ];

  # Shared floating/size window rules (laptop set; desktop adopts it).
  window_rule = [
    {
      match = {
        class = "^(pavucontrol)$";
      };
      float = true;
    }
    {
      match = {
        class = "^(nm-connection-editor)$";
      };
      float = true;
    }
    {
      match = {
        class = "^(blueman-manager)$";
      };
      float = true;
    }
    {
      match = {
        class = "^(pavucontrol)$";
      };
      size = [
        800
        600
      ];
    }
  ];

  # Shared keybinds. The 62 common binds are byte-identical between
  # desktop and laptop once emacsCmd, browserCmd, keyboardLayout,
  # micMuteCmd, brightnessUpCmd and brightnessDownCmd are
  # parameterized. Machine-only binds stay in the per-machine
  # modules and are appended with `++`.
  binds =
    {
      emacsCmd,
      browserCmd,
      keyboardLayout,
      micMuteCmd,
      brightnessUpCmd,
      brightnessDownCmd,
    }:
    [
      # Terminal
      {
        _args = [
          (lua ''mod .. " + Return"'')
          (lua ''hl.dsp.exec_cmd("alacritty")'')
        ];
      }

      # Program launcher
      {
        _args = [
          (lua ''mod .. " + space"'')
          (lua ''hl.dsp.exec_cmd("wofi --show drun")'')
        ];
      }
      {
        _args = [
          (lua ''mod .. " + ALT + t"'')
          (lua ''hl.dsp.exec_cmd("wofi --show window")'')
        ];
      }
      {
        _args = [
          (lua ''mod .. " + r"'')
          (lua ''hl.dsp.exec_cmd("wofi --show run")'')
        ];
      }

      # Emacs
      {
        _args = [
          (lua ''mod .. " + e"'')
          (lua ''hl.dsp.exec_cmd("${emacsCmd}")'')
        ];
      }

      # Web browser
      {
        _args = [
          (lua ''mod .. " + w"'')
          (lua ''hl.dsp.exec_cmd("${browserCmd}")'')
        ];
      }

      # File Manager
      {
        _args = [
          (lua ''mod .. " + m"'')
          (lua ''hl.dsp.exec_cmd("pcmanfm")'')
        ];
      }

      # Audio mixer
      {
        _args = [
          (lua ''mod .. " + p"'')
          (lua ''hl.dsp.exec_cmd("alacritty -e pulsemixer")'')
        ];
      }

      # Bluetooth manager
      {
        _args = [
          (lua ''mod .. " + b"'')
          (lua ''hl.dsp.exec_cmd("alacritty -e bluetui")'')
        ];
      }

      # emacse
      {
        _args = [
          (lua ''mod .. " + SHIFT + semicolon"'')
          (lua ''hl.dsp.exec_cmd("emacsclient -e '(emacs-everywhere)'")'')
        ];
      }

      # Close window
      {
        _args = [
          (lua ''mod .. " + q"'')
          (lua "hl.dsp.window.close()")
        ];
      }

      # Quit/restart Hyprland
      {
        _args = [
          (lua ''mod .. " + ALT + q"'')
          (lua "hl.dsp.exit()")
        ];
      }
      {
        _args = [
          (lua ''mod .. " + ALT + r"'')
          (lua ''hl.dsp.exec_cmd("hyprctl reload")'')
        ];
      }

      # Screenshots
      {
        _args = [
          (lua ''mod .. " + SHIFT + s"'')
          (lua ''hl.dsp.exec_cmd("grimblast copy area")'')
        ];
      }
      {
        _args = [
          "SHIFT + Print"
          (lua ''hl.dsp.exec_cmd("grimblast save area")'')
        ];
      }
      {
        _args = [
          "Print"
          (lua ''hl.dsp.exec_cmd("grimblast copy area")'')
        ];
      }

      # Fullscreen
      {
        _args = [
          (lua ''mod .. " + f"'')
          (lua "hl.dsp.window.fullscreen()")
        ];
      }

      # Window states
      {
        _args = [
          (lua ''mod .. " + t"'')
          (lua "hl.dsp.window.pseudo()")
        ];
      }
      {
        _args = [
          (lua ''mod .. " + s"'')
          (lua ''hl.dsp.window.float({ action = "toggle" })'')
        ];
      }

      # Focus windows
      {
        _args = [
          (lua ''mod .. " + h"'')
          (lua ''hl.dsp.focus({ direction = "left" })'')
        ];
      }
      {
        _args = [
          (lua ''mod .. " + j"'')
          (lua ''hl.dsp.focus({ direction = "down" })'')
        ];
      }
      {
        _args = [
          (lua ''mod .. " + k"'')
          (lua ''hl.dsp.focus({ direction = "up" })'')
        ];
      }
      {
        _args = [
          (lua ''mod .. " + l"'')
          (lua ''hl.dsp.focus({ direction = "right" })'')
        ];
      }

      # Move windows
      {
        _args = [
          (lua ''mod .. " + SHIFT + h"'')
          (lua ''hl.dsp.window.move({ direction = "left" })'')
        ];
      }
      {
        _args = [
          (lua ''mod .. " + SHIFT + j"'')
          (lua ''hl.dsp.window.move({ direction = "down" })'')
        ];
      }
      {
        _args = [
          (lua ''mod .. " + SHIFT + k"'')
          (lua ''hl.dsp.window.move({ direction = "up" })'')
        ];
      }
      {
        _args = [
          (lua ''mod .. " + SHIFT + l"'')
          (lua ''hl.dsp.window.move({ direction = "right" })'')
        ];
      }

      # Switch workspaces
      {
        _args = [
          (lua ''mod .. " + 1"'')
          (lua "hl.dsp.focus({ workspace = 1 })")
        ];
      }
      {
        _args = [
          (lua ''mod .. " + 2"'')
          (lua "hl.dsp.focus({ workspace = 2 })")
        ];
      }
      {
        _args = [
          (lua ''mod .. " + 3"'')
          (lua "hl.dsp.focus({ workspace = 3 })")
        ];
      }
      {
        _args = [
          (lua ''mod .. " + 4"'')
          (lua "hl.dsp.focus({ workspace = 4 })")
        ];
      }
      {
        _args = [
          (lua ''mod .. " + 5"'')
          (lua "hl.dsp.focus({ workspace = 5 })")
        ];
      }
      {
        _args = [
          (lua ''mod .. " + 6"'')
          (lua "hl.dsp.focus({ workspace = 6 })")
        ];
      }
      {
        _args = [
          (lua ''mod .. " + 7"'')
          (lua "hl.dsp.focus({ workspace = 7 })")
        ];
      }
      {
        _args = [
          (lua ''mod .. " + 8"'')
          (lua "hl.dsp.focus({ workspace = 8 })")
        ];
      }
      {
        _args = [
          (lua ''mod .. " + 9"'')
          (lua "hl.dsp.focus({ workspace = 9 })")
        ];
      }
      {
        _args = [
          (lua ''mod .. " + 0"'')
          (lua "hl.dsp.focus({ workspace = 10 })")
        ];
      }

      # Move active window to workspace
      {
        _args = [
          (lua ''mod .. " + SHIFT + 1"'')
          (lua "hl.dsp.window.move({ workspace = 1, follow = true })")
        ];
      }
      {
        _args = [
          (lua ''mod .. " + SHIFT + 2"'')
          (lua "hl.dsp.window.move({ workspace = 2, follow = true })")
        ];
      }
      {
        _args = [
          (lua ''mod .. " + SHIFT + 3"'')
          (lua "hl.dsp.window.move({ workspace = 3, follow = true })")
        ];
      }
      {
        _args = [
          (lua ''mod .. " + SHIFT + 4"'')
          (lua "hl.dsp.window.move({ workspace = 4, follow = true })")
        ];
      }
      {
        _args = [
          (lua ''mod .. " + SHIFT + 5"'')
          (lua "hl.dsp.window.move({ workspace = 5, follow = true })")
        ];
      }
      {
        _args = [
          (lua ''mod .. " + SHIFT + 6"'')
          (lua "hl.dsp.window.move({ workspace = 6, follow = true })")
        ];
      }
      {
        _args = [
          (lua ''mod .. " + SHIFT + 7"'')
          (lua "hl.dsp.window.move({ workspace = 7, follow = true })")
        ];
      }
      {
        _args = [
          (lua ''mod .. " + SHIFT + 8"'')
          (lua "hl.dsp.window.move({ workspace = 8, follow = true })")
        ];
      }
      {
        _args = [
          (lua ''mod .. " + SHIFT + 9"'')
          (lua "hl.dsp.window.move({ workspace = 9, follow = true })")
        ];
      }
      {
        _args = [
          (lua ''mod .. " + SHIFT + 0"'')
          (lua "hl.dsp.window.move({ workspace = 10, follow = true })")
        ];
      }

      # Scroll through workspaces
      {
        _args = [
          (lua ''mod .. " + bracketleft"'')
          (lua ''hl.dsp.focus({ workspace = "e-1" })'')
        ];
      }
      {
        _args = [
          (lua ''mod .. " + bracketright"'')
          (lua ''hl.dsp.focus({ workspace = "e+1" })'')
        ];
      }

      # Resize windows with keyboard
      {
        _args = [
          (lua ''mod .. " + ALT + h"'')
          (lua "hl.dsp.window.resize({ x = -20, y = 0, relative = true })")
        ];
      }
      {
        _args = [
          (lua ''mod .. " + ALT + j"'')
          (lua "hl.dsp.window.resize({ x = 0, y = 20, relative = true })")
        ];
      }
      {
        _args = [
          (lua ''mod .. " + ALT + k"'')
          (lua "hl.dsp.window.resize({ x = 0, y = -20, relative = true })")
        ];
      }
      {
        _args = [
          (lua ''mod .. " + ALT + l"'')
          (lua "hl.dsp.window.resize({ x = 20, y = 0, relative = true })")
        ];
      }

      # Volume keys (notify via volume-notify.sh from audio.nix,
      # mirroring laptop/function-keys.nix binds)
      {
        _args = [
          "XF86AudioLowerVolume"
          (lua ''hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- && ~/.local/bin/volume-notify.sh")'')
        ];
      }
      {
        _args = [
          "XF86AudioRaiseVolume"
          (lua ''hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+ && ~/.local/bin/volume-notify.sh")'')
        ];
      }
      {
        _args = [
          "XF86AudioMute"
          (lua ''hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle && ~/.local/bin/volume-notify.sh")'')
        ];
      }
      {
        _args = [
          "XF86AudioMicMute"
          (lua ''hl.dsp.exec_cmd("${micMuteCmd}")'')
        ];
      }

      # Backlight controls
      {
        _args = [
          "XF86MonBrightnessUp"
          (lua ''hl.dsp.exec_cmd("${brightnessUpCmd}")'')
        ];
      }
      {
        _args = [
          "XF86MonBrightnessDown"
          (lua ''hl.dsp.exec_cmd("${brightnessDownCmd}")'')
        ];
      }
      {
        _args = [
          (lua ''mod .. " + ALT + space"'')
          (lua ''hl.dsp.exec_cmd("hyprctl switchxkblayout ${keyboardLayout} next")'')
        ];
      }
      # Move/resize windows with mouse dragging (mouse binds)
      {
        _args = [
          (lua ''mod .. " + mouse:272"'')
          (lua "hl.dsp.window.drag()")
          { mouse = true; }
        ];
      }
      {
        _args = [
          (lua ''mod .. " + mouse:273"'')
          (lua "hl.dsp.window.resize()")
          { mouse = true; }
        ];
      }
    ];
}
