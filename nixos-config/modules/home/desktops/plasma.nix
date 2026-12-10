# modules/home/desktops/plasma.nix
# KDE Plasma desktop configuration for Home Manager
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

  # Common configuration for Plasma
  plasmaConfig = {
    # Qt/KDE theme settings
    home.sessionVariables = {
      QT_QPA_PLATFORMTHEME = lib.mkForce "kde";
      KDE_COLOR_SCHEME_PATH = "${config.xdg.configHome}/kdeglobals";
    };

    # KDE Global theme configuration
    xdg.configFile = {
      "kdeglobals".text = ''
        [Colors:Window]
        BackgroundNormal=${colors.background}
        BackgroundAlternate=${colors.surface}
        ForegroundNormal=${colors.foreground}
        ForegroundInactive=${colors.muted}
        DecorationFocus=${colors.focus}
        DecorationHover=${colors.blue}

        [Colors:Button]
        BackgroundNormal=${colors.surface}
        ForegroundNormal=${colors.foreground}
        BackgroundHover=${colors.raised}
        ForegroundHover=${colors.foreground}

        [Colors:Selection]
        BackgroundNormal=${colors.focus}
        ForegroundNormal=${colors.background}

        [Colors:Tooltip]
        BackgroundNormal=${colors.raised}
        ForegroundNormal=${colors.foreground}

        [Colors:View]
        BackgroundNormal=${colors.background}
        ForegroundNormal=${colors.foreground}

        [General]
        Name=CustomTheme
        ColorScheme=Custom

        [KDE]
        SingleClick=false

        [Icons]
        Theme=Breeze

        [Style]
        Name=Breeze
      '';

      "kwinrc".text = ''
        [org.kde.kdecoration2]
        BorderSize=None:4
        ButtonsOnLeft=
        ButtonsOnRight=Help,Minimize,Maximize,Close

        [org.kde.kwin]
        ActiveBorderColor=${colors.focus}
        InactiveBorderColor=${colors.border}
        ActiveTitlebarColor=${colors.surface}
        InactiveTitlebarColor=${colors.raised}
        ActiveTextColor=${colors.foreground}
        InactiveTextColor=${colors.muted}
      '';

      "plasmashellrc".text = ''
        [PlasmaTheme]
        DefaultPanelColor=${colors.surface}
        DefaultBackgroundColor=${colors.background}
        DefaultTextColor=${colors.foreground}
        DefaultFont=${font}
      '';
    };

    # Plasma packages
    home.packages = with pkgs; [
      # KDE Plasma core
      kdePackages.plasma-desktop
      kdePackages.kwin
      kdePackages.kded
      kdePackages.kdeclarative

      # KDE Applications
      kdePackages.dolphin
      kdePackages.kate
      kdePackages.konsole
      kdePackages.kcalc
      kdePackages.kcharselect
      kdePackages.kcolorchooser
      kdePackages.kdenlive
      kdePackages.kdf
      kdePackages.kgpg
      kdePackages.khelpcenter
      kdePackages.kmail
      kdePackages.korganizer

      # KDE Utilities
      kdePackages.ark
      kdePackages.filelight
      kdePackages.gwenview
      kdePackages.kamoso
      kdePackages.kcachegrind
      kdePackages.kfind
      kdePackages.kgraphviewer
      kdePackages.kleopatra
      kdePackages.krfb
      kdePackages.ksystemlog
      kdePackages.ktnef
      kdePackages.partitionmanager
      kdePackages.skanpage

      # System integration
      kdePackages.breeze
      kdePackages.breeze-gtk
      kdePackages.breeze-icons
      kdePackages.oxygen
      kdePackages.oxygen-icons

      # Additional utilities
      libsForQt5.qtstyleplugin-kvantum

      # Cursor theme
      apple-cursor

      # Notification daemon

      # Audio control
      pavucontrol

      # Network management
      networkmanagerapplet

      # Bluetooth
      blueman
    ];



    # Keybinding reference for Plasma. KDE shortcuts cannot be set
    # declaratively from Home Manager, so they must be configured manually:
    #   System Settings > Shortcuts > Custom Shortcuts (or per-component).
    # Exact mapping to mirror the Hyprland reference keymap (mod = Meta/Super):
    home.file.".local/bin/setup-plasma-keybindings" = {
      executable = true;
      text = ''
        #!/usr/bin/env bash
        # Plasma cannot take keybindings from Home Manager; configure these
        # manually in System Settings > Shortcuts (Meta = Super key):
        echo "Manual steps (System Settings > Shortcuts > Custom Shortcuts):"
        echo "  Meta+Return        -> alacritty                (new custom shortcut, command: alacritty)"
        echo "  Meta+Space         -> krunner (or rofi -show drun)  [Global Shortcuts > KRunner]"
        echo "  Meta+Alt+T         -> Window switcher: use built-in 'Window to Next Screen'/'Switch Window' -> set Meta+Alt+T on 'Switch to Window' (Alt+Tab replacement)"
        echo "  Meta+R             -> krunner run mode (or rofi -show run)"
        echo "  Meta+Shift+P       -> logout (Session > 'Log Out' -> Meta+Shift+P)"
        echo "  Meta+E             -> emacsclient -c"
        echo "  Meta+W             -> zen-beta"
        echo "  Meta+M             -> pcmanfm"
        echo "  Meta+P             -> alacritty -e pulsemixer"
        echo "  Meta+B             -> alacritty -e bluetui"
        echo "  Meta+Q             -> KWin 'Close Window' (already Meta+Q by default)"
        echo "  Meta+Shift+Q       -> KWin 'Quit' is not bound by default; bind 'Session Log Out' instead or leave"
        echo "  Meta+1..9,0        -> KWin 'Switch to Desktop 1..10' (Virtual Desktops shortcuts)"
        echo "  Meta+Shift+1..9,0  -> KWin 'Window to Desktop 1..10'"
        echo "  Meta+[ / Meta+]    -> KWin 'Switch to Previous/Next Desktop'"
        echo "  Meta+H/J/K/L       -> KWin 'Window Operations > Move Window' is mouse-driven; use 'Switch Window to Left/Right/Up/Down' or focus via Alt+Tab; set custom: kwriteconfig not available -> use 'Focus Window' custom shortcuts with wmctrl if installed"
        echo "  Meta+Shift+H/J/K/L -> KWin 'Window to Screen' style moves; or custom wmctrl commands"
        echo "  Screenshots        -> Spectacle: Meta+Shift+S (region), Print (fullscreen) - defaults already close"
        echo "  XF86Audio*         -> Media keys handled by KDE multimedia shortcuts by default"
      '';
    };

    # Machine-readable copy of the same mapping for reference
    home.file.".local/share/plasma/keybindings.md" = {
      text = ''
        # Plasma keybindings (manual setup required)

        KDE Plasma shortcuts are not declaratively writable from Home Manager.
        Configure in **System Settings > Shortcuts** to mirror the Hyprland
        reference keymap (mod = Meta/Super):

        | Shortcut | Action | Where |
        |---|---|---|
        | Meta+Return | `alacritty` | Custom Shortcuts |
        | Meta+Space | KRunner (`krunner`) or `rofi -show drun` | Global Shortcuts > KRunner |
        | Meta+Alt+T | Window switcher | Custom Shortcuts / Window Management |
        | Meta+R | `rofi -show run` (run dialog) | Custom Shortcuts |
        | Meta+Shift+P | Log out | Session |
        | Meta+E | `emacsclient -c` | Custom Shortcuts |
        | Meta+W | `zen-beta` | Custom Shortcuts |
        | Meta+M | `pcmanfm` | Custom Shortcuts |
        | Meta+P | `alacritty -e pulsemixer` | Custom Shortcuts |
        | Meta+B | `alacritty -e bluetui` | Custom Shortcuts |
        | Meta+Q | Close window (default) | KWin |
        | Meta+Shift+Q | Quit/logout | Session |
        | Meta+1..9,0 | Switch to Desktop 1..10 | Virtual Desktops |
        | Meta+Shift+1..9,0 | Window to Desktop 1..10 | Virtual Desktops |
        | Meta+[ / Meta+] | Previous/Next desktop | KWin |
        | Meta+H/J/K/L | Focus window left/down/up/right | Custom Shortcuts (Alt+Tab / wmctrl) |
        | Meta+Shift+H/J/K/L | Move window | Custom Shortcuts (wmctrl) |
        | Meta+Shift+S / Print | Spectacle region / fullscreen | Spectacle (defaults) |
        | XF86Audio* | Volume/mute | Multimedia keys (defaults) |
      '';
    };
  };
in
  plasmaConfig
