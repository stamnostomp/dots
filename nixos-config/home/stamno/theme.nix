# home/stamno/theme.nix
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  # Central theme definitions (colors, cursor name/size, font stack)
  themeDef = import ../../modules/theme-colors.nix;

  # Theme configuration. The old GTK theme package was removed together with
  # its flake input; the Sourcerer palette from modules/theme-colors.nix is
  # used directly (see colors below). GTK apps get the system/Breeze dark theme
  # unless a host overrides it.
  theme = {
    name = "Breeze-Dark";
    package = pkgs.kdePackages.breeze;
    # Classic black macOS arrow (apple-cursor ships "macOS" and "macOS-White")
    cursor = themeDef.cursor // {
      package = pkgs.apple-cursor;
    };
    icons = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
    inherit (themeDef) colors font fontSize;
  };

  # Helper function to convert hex to rgba
  hexToRgba =
    hex: opacity:
    let
      r = builtins.substring 1 2 hex;
      g = builtins.substring 3 2 hex;
      b = builtins.substring 5 2 hex;

      # Convert hex to decimal
      hexToDec =
        hex:
        let
          chars = lib.stringToCharacters hex;
          value =
            c:
            let
              v = builtins.substring 0 1 (lib.toLower c);
            in
            if v == "a" then
              10
            else if v == "b" then
              11
            else if v == "c" then
              12
            else if v == "d" then
              13
            else if v == "e" then
              14
            else if v == "f" then
              15
            else
              lib.toInt v;
        in
        (value (builtins.elemAt chars 0)) * 16 + (value (builtins.elemAt chars 1));

      # Convert to rgba format
      dec_r = hexToDec r;
      dec_g = hexToDec g;
      dec_b = hexToDec b;
    in
    "rgba(${toString dec_r}, ${toString dec_g}, ${toString dec_b}, ${toString opacity})";

  # Create a script derivation for cursor fix that runs AFTER home-manager
  # This instead of creating files that conflict with home-manager
  cursorFix = pkgs.writeScriptBin "fix-cursor" ''
    #!/usr/bin/env bash

    # Set cursor theme
    export XCURSOR_THEME="${theme.cursor.name}"
    export XCURSOR_SIZE="${toString theme.cursor.size}"

    # Do NOT create these directories or symlinks - they are managed by Home Manager now
    # Instead, just ensure the cursor is properly set in Hyprland
    if command -v hyprctl &>/dev/null && pgrep -x Hyprland &>/dev/null; then
      hyprctl setcursor "${theme.cursor.name}" "${toString theme.cursor.size}"
    fi

    echo "Cursor theme set to ${theme.cursor.name} with size ${toString theme.cursor.size}"
  '';

  # Create a script to clean up previous GTK fixes
  cleanupGtkFixes = pkgs.writeScriptBin "cleanup-gtk-fixes" ''
    #!/usr/bin/env bash

    # Define paths to clean up
    GTK3_CSS="$HOME/.config/gtk-3.0/gtk.css"
    GTK4_CSS="$HOME/.config/gtk-4.0/gtk.css"
    GTK3_FLATPAK="$HOME/.config/gtk-3.0/flatpak-overrides/gtk.css"
    GTK4_FLATPAK="$HOME/.config/gtk-4.0/flatpak-overrides/gtk.css"
    STEAM_CSS="$HOME/.local/share/Steam/skins/Sourcerer/resource/styles.css"
    STEAM_LAYOUT="$HOME/.local/share/Steam/skins/Sourcerer/resource/layout.css"

    # Function to reset a CSS file
    reset_css() {
      local file="$1"
      if [ -f "$file" ]; then
        echo "Removing custom CSS from $file"
        rm -f "$file"
      fi
    }

    # Reset all CSS files
    reset_css "$GTK3_CSS"
    reset_css "$GTK4_CSS"
    reset_css "$GTK3_FLATPAK"
    reset_css "$GTK4_FLATPAK"
    reset_css "$STEAM_CSS"
    reset_css "$STEAM_LAYOUT"

    echo "All custom GTK fixes have been cleaned up. You should log out and back in for the changes to take effect."
  '';

  # Create a script to set Papirus folder color to match Sourcerer cyan
  papirusFolderColor = pkgs.writeScriptBin "set-papirus-folder-color" ''
    #!/usr/bin/env bash

    # Check if papirus-folders is installed
    if ! command -v papirus-folders &> /dev/null; then
      echo "papirus-folders not found. Installing..."
      ${pkgs.papirus-folders}/bin/papirus-folders -h &> /dev/null
    fi

    # Set the folder color to cyan (matching Sourcerer cyan)
    ${pkgs.papirus-folders}/bin/papirus-folders -C cyan --theme Papirus-Dark

    echo "Papirus folder color set to cyan for Papirus-Dark theme"
  '';
in
{
  # Set cursor environment variables consistently
  home.sessionVariables = {
    XCURSOR_PATH = "${config.home.profileDirectory}/share/icons:${theme.cursor.package}/share/icons";
    XCURSOR_THEME = theme.cursor.name;
    XCURSOR_SIZE = toString theme.cursor.size;
    GTK_THEME = theme.name;
    # Use mkForce to override the conflicting definition
    GTK2_RC_FILES = lib.mkForce "${config.xdg.configHome}/gtk-2.0/gtkrc:${config.home.homeDirectory}/.gtkrc-2.0";
    XDG_DATA_DIRS = "${config.home.profileDirectory}/share:\${XDG_DATA_DIRS}";
  };

  # Set consistent cursor configuration across the system for X11
  # THIS IS THE IMPORTANT PART - LET HOME MANAGER HANDLE THE CURSOR THEME
  home.pointerCursor = {
    enable = true;
    name = theme.cursor.name;
    package = theme.cursor.package;
    size = theme.cursor.size;
    gtk.enable = true;
    x11.enable = true;
  };

  # Configure GTK theme
  gtk = {
    enable = true;
    theme = {
      name = theme.name;
      package = theme.package;
    };
    iconTheme = {
      name = theme.icons.name;
      package = theme.icons.package;
    };
    cursorTheme = {
      name = theme.cursor.name;
      package = theme.cursor.package;
      size = theme.cursor.size;
    };
    gtk2.extraConfig = ''
      gtk-theme-name="${theme.name}"
      gtk-icon-theme-name="${theme.icons.name}"
      gtk-cursor-theme-name="${theme.cursor.name}"
      gtk-cursor-theme-size=${toString theme.cursor.size}
      gtk-button-images=0
      gtk-menu-images=0
      gtk-enable-event-sounds=0
      gtk-enable-input-feedback-sounds=0
      gtk-xft-antialias=1
      gtk-xft-hinting=1
      gtk-xft-hintstyle="hintslight"
      gtk-xft-rgba="rgb"
      gtk-application-prefer-dark-theme=1
    '';
    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
      gtk-primary-button-warps-slider = false;
    };
    gtk4.theme = config.gtk.theme;
    gtk4.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
      gtk-primary-button-warps-slider = false;
    };
  };

  # Qt apps: use Qt's native GTK3 platform theme plugin so Qt follows the
  # system GTK theme (colors, fonts, dark preference, GTK file dialogs).
  # This also exports QT_QPA_PLATFORMTHEME=gtk3 into the systemd user session.
  qt = {
    enable = true;
    platformTheme.name = "gtk3";
  };

  # GTK4 apps on Wayland use the portal/dconf for color-scheme, not settings.ini
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      gtk-theme = theme.name;
      icon-theme = theme.icons.name;
      cursor-theme = theme.cursor.name;
      cursor-size = theme.cursor.size;
    };
  };

  # Configure Wofi application launcher with theme
  programs.wofi = {
    enable = true;
    settings = {
      width = 500;
      height = 400;
      location = "center";
      show = "drun";
      prompt = "Search...";
      filter_rate = 100;
      allow_markup = true;
      no_actions = true;
      halign = "fill";
      orientation = "vertical";
      content_halign = "fill";
      insensitive = true;
      allow_images = true;
      image_size = 24;
    };
    style = ''
      * {
        font-family: ${theme.font};
        font-size: ${theme.fontSize};
        border: none;
        border-radius: 0;
      }

      window {
        background-color: ${theme.colors.background};
        color: ${theme.colors.foreground};
        border: 2px solid ${theme.colors.cyan};
        border-radius: 8px;
      }

      #input {
        border: 2px solid ${theme.colors.black};
        background-color: ${theme.colors.brightBlack};
        color: ${theme.colors.foreground};
        border-radius: 4px;
        margin: 4px;
        padding: 8px;
      }

      #outer-box {
        margin: 10px;
      }

      #entry:selected {
        background-color: ${theme.colors.blue};
        color: ${theme.colors.background};
        border-radius: 4px;
      }

      #text:selected {
        color: ${theme.colors.background};
      }
    '';
  };

  # Explicit GTK settings files
  xdg.configFile = {
    # Hyprcursor configuration
    "hyprcursor/hyprcursor.toml".text = ''
      theme = "${theme.cursor.name}"
      size = ${toString theme.cursor.size}
    '';

    # Hyprland cursor config
    "hypr/cursor.conf".text = ''
      env = XCURSOR_SIZE,${toString theme.cursor.size}
      env = XCURSOR_THEME,${theme.cursor.name}
    '';

    # Sourcerer for Alacritty
    "alacritty/sourcerer.toml".text = ''
      # Sourcerer theme for Alacritty

      [colors.primary]
      background = "${theme.colors.background}"
      foreground = "${theme.colors.foreground}"

      [colors.cursor]
      text = "${theme.colors.background}"
      cursor = "${theme.colors.foreground}"

      [colors.normal]
      black = "${theme.colors.black}"
      red = "${theme.colors.red}"
      green = "${theme.colors.green}"
      yellow = "${theme.colors.yellow}"
      blue = "${theme.colors.blue}"
      magenta = "${theme.colors.magenta}"
      cyan = "${theme.colors.cyan}"
      white = "${theme.colors.white}"

      [colors.bright]
      black = "${theme.colors.brightBlack}"
      red = "${theme.colors.brightRed}"
      green = "${theme.colors.brightGreen}"
      yellow = "${theme.colors.brightYellow}"
      blue = "${theme.colors.brightBlue}"
      magenta = "${theme.colors.brightMagenta}"
      cyan = "${theme.colors.brightCyan}"
      white = "${theme.colors.brightWhite}"
    '';

    # Set Alacritty to use the Sourcerer theme by default
    "alacritty/alacritty.toml".text = ''
      import = ["~/.config/alacritty/sourcerer.toml"]
    '';

    # Kitty themes
    "kitty/sourcerer.conf".text = ''
      # Sourcerer theme for Kitty
      foreground              ${theme.colors.foreground}
      background              ${theme.colors.background}
      selection_foreground    ${theme.colors.background}
      selection_background    ${theme.colors.white}

      cursor                  ${theme.colors.foreground}
      cursor_text_color       ${theme.colors.background}

      # Black
      color0                  ${theme.colors.black}
      color8                  ${theme.colors.brightBlack}

      # Red
      color1                  ${theme.colors.red}
      color9                  ${theme.colors.brightRed}

      # Green
      color2                  ${theme.colors.green}
      color10                 ${theme.colors.brightGreen}

      # Yellow
      color3                  ${theme.colors.yellow}
      color11                 ${theme.colors.brightYellow}

      # Blue
      color4                  ${theme.colors.blue}
      color12                 ${theme.colors.brightBlue}

      # Magenta
      color5                  ${theme.colors.magenta}
      color13                 ${theme.colors.brightMagenta}

      # Cyan
      color6                  ${theme.colors.cyan}
      color14                 ${theme.colors.brightCyan}

      # White
      color7                  ${theme.colors.white}
      color15                 ${theme.colors.brightWhite}

      # Tabs
      active_tab_foreground   ${theme.colors.background}
      active_tab_background   ${theme.colors.cyan}
      inactive_tab_foreground ${theme.colors.white}
      inactive_tab_background ${theme.colors.black}
      tab_bar_background      ${theme.colors.background}

      # Windows
      active_border_color     ${theme.colors.cyan}
      inactive_border_color   ${theme.colors.black}
    '';

    # Make kitty use the theme by default
    "kitty/kitty.conf".text = ''
      include ~/.config/kitty/sourcerer.conf
    '';
  };

  # Steam client skin (loaded by the Millennium mod loader, see
  # programs.steam.package in modules/system/desktop.nix). The CSS files in
  # ./theme/steam use @placeholders@ that are substituted here from the
  # central Sourcerer palette, so the Steam skin always tracks theme.colors.
  home.file =
    let
      c = theme.colors;
      vars = {
        background = c.background;
        foreground = c.foreground;
        black = c.black;
        red = c.red;
        green = c.green;
        yellow = c.yellow;
        blue = c.blue;
        magenta = c.magenta;
        cyan = c.cyan;
        white = c.white;
        brightBlack = c.brightBlack;
        brightCyan = c.brightCyan;
        font = theme.font;
      };
      themeFiles = [
        "skin.json"
        "libraryroot.custom.css"
        "friends.custom.css"
        "bigpicture.custom.css"
        "webkit.css"
      ];
      # builtins.replaceStrings (unlike pkgs.replaceVars) does not error when a
      # placeholder is absent from a given file, so one shared var set works
      # for all theme files.
      subst =
        f:
        builtins.replaceStrings (map (k: "@${k}@") (builtins.attrNames vars)) (map (k: vars.${k}) (
          builtins.attrNames vars
        )) (builtins.readFile (./theme/steam + "/${f}"));
      mkEntries =
        prefix:
        lib.listToAttrs (
          map (f: {
            name = "${prefix}/Sourcerer/${f}";
            value.text = subst f;
          }) themeFiles
        );
    in
    # Millennium 3.x scans <steam>/millennium/themes; older loaders and SFP
    # use <steam>/steamui/skins. Install into both so the skin is found
    # regardless of loader version.
    (mkEntries ".local/share/Steam/millennium/themes")
    // (mkEntries ".local/share/Steam/steamui/skins");

  # Update Hyprland configuration with the theme colors (Lua form, appended
  # after settings like the previous hyprlang block was).
  wayland.windowManager.hyprland.extraConfig = ''
    -- Sourcerer Theme Colors (from modules/theme-colors.nix)
    hl.config({
      general = {
        col = {
          active_border = "rgb(${builtins.substring 1 6 theme.colors.focus})",
          inactive_border = "rgb(${builtins.substring 1 6 theme.colors.muted})",
        },
      },
      group = {
        col = {
          border_active = "rgb(${builtins.substring 1 6 theme.colors.focus})",
          border_inactive = "rgb(${builtins.substring 1 6 theme.colors.muted})",
          border_locked_active = "rgb(${builtins.substring 1 6 theme.colors.magenta})",
          border_locked_inactive = "rgb(${builtins.substring 1 6 theme.colors.raised})",
        },
      },
    })
  '';

  # Generate wallpaper with the Sourcerer colors - FIXED version without text annotation
  # ${pkgs.imagemagick}/bin/magick -size 1920x1080 gradient:${theme.colors.background}-${theme.colors.black} ~/.config/hypr/wallpaper.png
  home.activation.generateWallpaper = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p ~/.config/hypr
    # Copy the wallpaper from the nix store into place (used by hyprpaper.conf
    # preloading at next startup)
    cp ${./theme/wallpaper.png} ~/.config/hypr/wallpaper.png
    # If a session is running, tell hyprpaper to load the store path directly.
    # hyprpaper caches preloaded images, so re-pointing it at a brand-new path
    # forces it to actually read the new file instead of showing the stale one.
    if command -v hyprctl &>/dev/null && pgrep -x Hyprland &>/dev/null && pgrep -x hyprpaper &>/dev/null; then
      for mon in $(hyprctl monitors | grep '^Monitor' | cut -d' ' -f2); do
        hyprctl hyprpaper wallpaper "$mon,${./theme/wallpaper.png}" || true
      done
    fi
  '';

  # Add scripts and packages
  home.packages = with pkgs; [
    # Our custom script packages
    cursorFix
    papirusFolderColor
    cleanupGtkFixes

    # UI fonts referenced by the shared font stack (waybar/wofi)
    # cherry ships X11 core-font index files (fonts.dir/fonts.scale) that
    # collide with dina-font's (from doom-emacs.nix) in buildEnv; fontconfig
    # doesn't need them, so strip them.
    # (postFixup, not postInstall: cherry's custom installPhase skips hooks)
    (cherry.overrideAttrs (old: {
      # $src is fetchFromGitHub's already-unpacked directory tree
      # (read-only 555, epoch-1970); stdenv's default unpackPhase copies it
      # with `cp -r --preserve=timestamps --reflink=auto`, which fails
      # setting permissions on it. Copy its contents with plain cp into
      # ./source and point sourceRoot there instead. (dontUnpack+preBuild
      # cannot work: the preBuild hook only runs inside stdenv's default
      # buildPhase, which cherry overrides.) chmod -R u+w mirrors the
      # default unpackPhase: a plain cp of a 555 tree stays read-only, but
      # patchShebangs/make.sh must write *.otb in sourceRoot.
      unpackPhase = ''
        runHook preUnpack
        mkdir -p source
        cp -r -- $src/. source/
        chmod -R u+w -- source
        sourceRoot=$PWD/source
        runHook postUnpack
      '';
      postFixup = (old.postFixup or "") + ''
        rm -f $out/share/fonts/misc/fonts.dir $out/share/fonts/misc/fonts.scale
      '';
    }))
    cozette

    # Theme dependencies

    # GTK theme - corrected path
    gnome-themes-extra

    # Icon theme
    papirus-icon-theme
    papirus-folders # This has the CLI tool to change folder colors

    # Cursor theme - HOME MANAGER WILL HANDLE THE SYMLINKS
    theme.cursor.package

    # GTK configuration tools
    dconf
    gnome-themes-extra

    # Add xorg utils for cursor settings
    xcursorgen
    xrdb
  ];

  # Activation hooks to ensure themes are applied
  # IMPORTANT: This now runs AFTER Home Manager has set up the cursor theme files
  home.activation = {
    setupTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      # Set GTK theme using gsettings (works for both GNOME and XFCE)
      # Only run if gsettings is available (dconf/gsettings work in XFCE too)
      if command -v gsettings >/dev/null 2>&1; then
        # Try to set GNOME settings (won't error if schema doesn't exist)
        if gsettings list-schemas | grep -q "org.gnome.desktop.interface"; then
          $DRY_RUN_CMD gsettings set org.gnome.desktop.interface gtk-theme "${theme.name}" 2>/dev/null || true
          $DRY_RUN_CMD gsettings set org.gnome.desktop.interface icon-theme "${theme.icons.name}" 2>/dev/null || true
          $DRY_RUN_CMD gsettings set org.gnome.desktop.interface cursor-theme "${theme.cursor.name}" 2>/dev/null || true
          $DRY_RUN_CMD gsettings set org.gnome.desktop.interface cursor-size ${toString theme.cursor.size} 2>/dev/null || true
        fi

        # XFCE-specific settings
        if command -v xfconf-query >/dev/null 2>&1; then
          $DRY_RUN_CMD xfconf-query -c xsettings -p /Net/ThemeName -s "${theme.name}" 2>/dev/null || true
          $DRY_RUN_CMD xfconf-query -c xsettings -p /Net/IconThemeName -s "${theme.icons.name}" 2>/dev/null || true
          $DRY_RUN_CMD xfconf-query -c xsettings -p /Gtk/CursorThemeName -s "${theme.cursor.name}" 2>/dev/null || true
          $DRY_RUN_CMD xfconf-query -c xsettings -p /Gtk/CursorThemeSize -s ${toString theme.cursor.size} 2>/dev/null || true
        fi
      fi

      # Run cursor fix script - but this no longer creates symlinks that conflict
      $DRY_RUN_CMD ${cursorFix}/bin/fix-cursor

      # Set Papirus folder color
      if [ -x "${pkgs.papirus-folders}/bin/papirus-folders" ]; then
        $DRY_RUN_CMD ${papirusFolderColor}/bin/set-papirus-folder-color
      fi
    '';
  };
}
