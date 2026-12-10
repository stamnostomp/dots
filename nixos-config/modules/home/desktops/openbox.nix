# modules/home/desktops/openbox.nix
# Openbox desktop configuration (X11 stacking window manager) for Home Manager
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
  cursorTheme = colorsDef.cursor;
  font = colorsDef.font;

  # Common configuration for Openbox
  openboxConfig = {
    # Environment variables
    home.sessionVariables = {
      QT_QPA_PLATFORMTHEME = "gtk3";
    };

    # Openbox configuration files
    xdg.configFile = {
      # Openbox configuration
      "openbox/rc.xml".text = ''
        <?xml version="1.0" encoding="UTF-8"?>
        <openbox_config xmlns="http://openbox.org/3.4/rc">
          <resistance>
            <strength>10</strength>
            <screen_edge_strength>20</screen_edge_strength>
          </resistance>

          <focus>
            <focusNew>yes</focusNew>
            <followMouse>no</followMouse>
            <autoRaise>no</autoRaise>
            <underMouse>yes</underMouse>
          </focus>

          <placement>
            <policy>Smart</policy>
          </placement>

          <theme>
            <name>Breeze-Dark</name>
            <titleLayout>NLIMC</titleLayout>
            <keepBorder>yes</keepBorder>
          </theme>

          <desktops>
            <number>10</number>
            <firstdesk>1</firstdesk>
            <names>
              <name>1</name>
              <name>2</name>
              <name>3</name>
              <name>4</name>
              <name>5</name>
              <name>6</name>
              <name>7</name>
              <name>8</name>
              <name>9</name>
              <name>10</name>
            </names>
            <popupTime>875</popupTime>
          </desktops>

          <resize>
            <drawContents>yes</drawContents>
          </resize>

          <dock>
            <position>TopLeft</position>
            <floatingX>0</floatingX>
            <floatingY>0</floatingY>
            <noStrut>no</noStrut>
            <stacking>Above</stacking>
            <direction>Vertical</direction>
            <autoHide>no</autoHide>
            <hideDelay>300</hideDelay>
            <showDelay>300</showDelay>
          </dock>

          <keyboard>
            <chainQuitKey>C-g</chainQuitKey>
            <!-- Keymap mirrors the Hyprland reference (mod = Super/W) -->
            <!-- Terminal -->
            <keybind key="W-Return">
              <action name="Execute"><command>alacritty</command></action>
            </keybind>
            <!-- Launcher (rofi on X11; wofi is wayland-only) -->
            <keybind key="W-space">
              <action name="Execute"><command>rofi -show drun</command></action>
            </keybind>
            <!-- Window switcher -->
            <keybind key="W-A-t">
              <action name="NextWindow"/>
            </keybind>
            <!-- Run dialog -->
            <keybind key="W-r">
              <action name="Execute"><command>rofi -show run</command></action>
            </keybind>
            <!-- Logout / power menu -->
            <keybind key="W-S-p">
              <action name="Execute"><command>openbox --exit</command></action>
            </keybind>
            <!-- Emacs -->
            <keybind key="W-e">
              <action name="Execute"><command>emacsclient -c</command></action>
            </keybind>
            <!-- Browser (zen) -->
            <keybind key="W-w">
              <action name="Execute"><command>zen-beta</command></action>
            </keybind>
            <!-- File manager -->
            <keybind key="W-m">
              <action name="Execute"><command>pcmanfm</command></action>
            </keybind>
            <!-- Audio mixer -->
            <keybind key="W-p">
              <action name="Execute"><command>alacritty -e pulsemixer</command></action>
            </keybind>
            <!-- Bluetooth manager -->
            <keybind key="W-b">
              <action name="Execute"><command>alacritty -e bluetui</command></action>
            </keybind>
            <!-- Close window -->
            <keybind key="W-q">
              <action name="Close"/>
            </keybind>
            <!-- Quit session -->
            <keybind key="W-S-q">
              <action name="Exit"/>
            </keybind>
            <!-- Workspaces: Super+1..9/0 switch, Super+Shift+1..9/0 send -->
            <keybind key="W-1"><action name="GoToDesktop"><to>1</to></action></keybind>
            <keybind key="W-2"><action name="GoToDesktop"><to>2</to></action></keybind>
            <keybind key="W-3"><action name="GoToDesktop"><to>3</to></action></keybind>
            <keybind key="W-4"><action name="GoToDesktop"><to>4</to></action></keybind>
            <keybind key="W-S-1"><action name="SendToDesktop"><to>1</to></action></keybind>
            <keybind key="W-S-2"><action name="SendToDesktop"><to>2</to></action></keybind>
            <keybind key="W-S-3"><action name="SendToDesktop"><to>3</to></action></keybind>
            <keybind key="W-S-4"><action name="SendToDesktop"><to>4</to></action></keybind>
            <keybind key="W-5"><action name="GoToDesktop"><to>5</to></action></keybind>
            <keybind key="W-6"><action name="GoToDesktop"><to>6</to></action></keybind>
            <keybind key="W-7"><action name="GoToDesktop"><to>7</to></action></keybind>
            <keybind key="W-8"><action name="GoToDesktop"><to>8</to></action></keybind>
            <keybind key="W-9"><action name="GoToDesktop"><to>9</to></action></keybind>
            <keybind key="W-0"><action name="GoToDesktop"><to>10</to></action></keybind>
            <keybind key="W-S-5"><action name="SendToDesktop"><to>5</to></action></keybind>
            <keybind key="W-S-6"><action name="SendToDesktop"><to>6</to></action></keybind>
            <keybind key="W-S-7"><action name="SendToDesktop"><to>7</to></action></keybind>
            <keybind key="W-S-8"><action name="SendToDesktop"><to>8</to></action></keybind>
            <keybind key="W-S-9"><action name="SendToDesktop"><to>9</to></action></keybind>
            <keybind key="W-S-0"><action name="SendToDesktop"><to>10</to></action></keybind>
            <!-- Prev/next workspace -->
            <keybind key="W-bracketleft">
              <action name="DesktopPrevious"><dialog>no</dialog></action>
            </keybind>
            <keybind key="W-bracketright">
              <action name="DesktopNext"><dialog>no</dialog></action>
            </keybind>
            <!-- Focus: Super+H/J/K/L -->
            <keybind key="W-h"><action name="DirectionalFocusWest"/></keybind>
            <keybind key="W-j"><action name="DirectionalFocusSouth"/></keybind>
            <keybind key="W-k"><action name="DirectionalFocusNorth"/></keybind>
            <keybind key="W-l"><action name="DirectionalFocusEast"/></keybind>
            <!-- Move window: Super+Shift+H/J/K/L (20px steps) -->
            <keybind key="W-S-h"><action name="MoveRelative"><x>-20</x><y>0</y></action></keybind>
            <keybind key="W-S-j"><action name="MoveRelative"><x>0</x><y>20</y></action></keybind>
            <keybind key="W-S-k"><action name="MoveRelative"><x>0</x><y>-20</y></action></keybind>
            <keybind key="W-S-l"><action name="MoveRelative"><x>20</x><y>0</y></action></keybind>
            <!-- Screenshots -->
            <keybind key="W-S-s">
              <action name="Execute"><command>scrot -s</command></action>
            </keybind>
            <keybind key="Print">
              <action name="Execute"><command>scrot</command></action>
            </keybind>
            <!-- Volume / mute (XF86 keys) -->
            <keybind key="XF86AudioLowerVolume">
              <action name="Execute"><command>pactl set-sink-volume @DEFAULT_SINK@ -5%</command></action>
            </keybind>
            <keybind key="XF86AudioRaiseVolume">
              <action name="Execute"><command>pactl set-sink-volume @DEFAULT_SINK@ +5%</command></action>
            </keybind>
            <keybind key="XF86AudioMute">
              <action name="Execute"><command>pactl set-sink-mute @DEFAULT_SINK@ toggle</command></action>
            </keybind>
            <keybind key="XF86AudioMicMute">
              <action name="Execute"><command>pactl set-source-mute @DEFAULT_SOURCE@ toggle</command></action>
            </keybind>
            <!-- Window switcher (alt-tab style, also on Super+Alt+T above) -->
            <keybind key="A-Tab">
              <action name="NextWindow"/>
            </keybind>
            <keybind key="A-S-Tab">
              <action name="PreviousWindow"/>
            </keybind>
          </keyboard>

          <mouse>
            <dragThreshold>8</dragThreshold>
            <doubleClickTime>200</doubleClickTime>
            <screenEdgeWarpTime>0</screenEdgeWarpTime>
            <!-- Window frame: click-to-focus, menu, raise/lower -->
            <context name="Frame">
              <mousebind button="Left" action="Press">
                <action name="Focus"/>
                <action name="Raise"/>
              </mousebind>
              <mousebind button="Right" action="Press">
                <action name="Focus"/>
                <action name="Raise"/>
                <action name="ShowMenu">
                  <menu>client-menu</menu>
                </action>
              </mousebind>
              <mousebind button="Middle" action="Press">
                <action name="Focus"/>
                <action name="Lower"/>
              </mousebind>
            </context>
            <!-- Desktop background: wheel switches workspaces -->
            <context name="Root">
              <mousebind button="Up" action="Click">
                <action name="DesktopPrevious"/>
              </mousebind>
              <mousebind button="Down" action="Click">
                <action name="DesktopNext"/>
              </mousebind>
              <mousebind button="A-Up" action="Click">
                <action name="DesktopPrevious"/>
              </mousebind>
              <mousebind button="A-Down" action="Click">
                <action name="DesktopNext"/>
              </mousebind>
            </context>
          </mouse>

          <menu>
            <!-- Resolves to ~/.config/openbox/menu.xml installed below -->
            <file>menu.xml</file>
            <showIcons>yes</showIcons>
          </menu>

          <applications>
            <application name="firefox" class="Firefox" type="normal">
              <position force="no">
                <x>center</x>
                <y>center</y>
              </position>
              <focus>yes</focus>
              <desktop>1</desktop>
              <layer>normal</layer>
              <iconic>no</iconic>
              <skip_pager>no</skip_pager>
              <skip_taskbar>no</skip_taskbar>
              <fullscreen>no</fullscreen>
              <maximized>no</maximized>
            </application>
          </applications>
        </openbox_config>
      '';

      # Openbox menu
      "openbox/menu.xml".text = ''
        <?xml version="1.0" encoding="UTF-8"?>
        <openbox_menu xmlns="http://openbox.org/3.4/menu">
          <menu id="root-menu" label="Openbox 3">
            <item label="Terminal">
              <action name="Execute">
                <command>alacritty</command>
              </action>
            </item>
            <item label="Firefox">
              <action name="Execute">
                <command>firefox</command>
              </action>
            </item>
            <item label="File Manager">
              <action name="Execute">
                <command>pcmanfm</command>
              </action>
            </item>
            <item label="Rofi">
              <action name="Execute">
                <command>rofi -show drun</command>
              </action>
            </item>
            <separator/>
            <item label="Lock Screen">
              <action name="Execute">
                <command>betterlockscreen -l</command>
              </action>
            </item>
            <item label="Logout">
              <action name="Execute">
                <command>openbox --exit</command>
              </action>
            </item>
          </menu>
        </openbox_menu>
      '';

      # Openbox autostart (run by openbox via ~/.config/openbox/autostart).
      # dunst is provided by modules/home/desktop/dunst.nix, imported by
      # home/stamno/default.nix for the openbox/dwm sessions; it is only
      # launched here. tint2 and picom are native Openbox components.
      "openbox/autostart".text = ''
        #!/bin/sh
        tint2 &
        picom --config ${config.xdg.configHome}/picom.conf &
        dunst &
      '';
      "openbox/autostart".executable = true;

      # Tint2 panel configuration
      "tint2/tint2rc".text = ''
        # Tint2 configuration
        # Panel
        panel_items = TSCB
        panel_size = 100%x24
        panel_position = bottom center
        panel_layer = bottom
        panel_background_id = 1

        # Taskbar
        taskbar_mode = multi_desktop
        taskbar_padding = 2 2
        taskbar_background_id = 0

        # Tasks
        task_text = yes
        task_icon = yes
        task_centered = yes
        task_maximum_size = 140 35
        task_padding = 4 2
        task_font_color = ${colors.foreground} 100
        task_active_font_color = ${colors.foreground} 100
        task_urgent_font_color = ${colors.red} 100
        task_iconified_font_color = ${colors.muted} 100

        # System tray
        systray_padding = 2 2 2
        systray_background_id = 0
        systray_icon_size = 20
        systray_icon_asb = 100 0 0

        # Clock
        time1_format = %H:%M:%S
        time1_font_color = ${colors.foreground} 100
        time1_padding = 4 2

        # Battery
        battery_padding = 2 2
        battery_font_color = ${colors.foreground} 100
        battery_low_color = ${colors.red} 100

        # Colors
        panel_background_color = ${colors.surface} 100
        task_active_background_color = ${colors.focus} 50
        task_urgent_background_color = ${colors.red} 50
      '';

      # Picom configuration
      "picom.conf".text = ''
        # Picom configuration for Openbox
        backend = "glx";
        vsync = true;

        # Shadows
        shadow = true;
        shadow-radius = 12;
        shadow-opacity = 0.7;
        shadow-offset-x = -15;
        shadow-offset-y = -15;
        shadow-exclude = [
          "_NET_WM_STATE@:32a = _NET_WM_STATE_FULLSCREEN@:32a",
          "_NET_WM_STATE@:32a = _NET_WM_STATE_MAXIMIZED_HORZ@:32a"
        ];

        # Fading
        fading = true;
        fade-in-step = 0.03;
        fade-out-step = 0.03;
        fade-delta = 4;

        # Transparency
        opacity-rule = [
          "90:class_g = 'Alacritty'",
          "90:class_g = 'URxvt'",
          "90:class_g = 'XTerm'",
          "100:class_g = 'Firefox'",
          "100:class_g = 'Chromium'",
          "100:class_g = 'kate'",
          "100:class_g = 'Dolphin'"
        ];
      '';
    };

    # Openbox packages
    home.packages = with pkgs; [
      # Window manager
      openbox

      # Panel
      tint2

      # Compositing manager
      picom

      # File managers
      pcmanfm
      thunar

      # Terminal
      alacritty
      kitty

      # Application launcher
      rofi

      # Notification daemon
      libnotify

      # Audio control
      pavucontrol
      pulsemixer

      # Network management
      networkmanagerapplet

      # Bluetooth
      blueman

      # Clipboard utilities
      wl-clipboard
      xclip

      # Screenshot tools
      flameshot
      scrot

      # Wallpaper
      feh

      # Lock screen
      betterlockscreen

      # System utilities
      gnome-keyring

      # Cursor theme
      apple-cursor

      # Fonts
      nerd-fonts.jetbrains-mono
      nerd-fonts.fira-code

      # Icons
      papirus-icon-theme
    ];
  };

in
  openboxConfig
