# modules/home/desktop/audio.nix
{
  config,
  lib,
  pkgs,
  ...
}:

{
  # Audio mixer decision (audit Step3): pulsemixer is the ONE mixer.
  # - All existing call sites already use pulsemixer:
  #   waybar.nix on-click, hyprland.nix Super+P, openbox/plasma binds.
  # - pulsemixer package is installed via home/stamno/programs.nix.
  # - Removed dead pavucontrol-launch script (defined once, called
  #   nowhere) and the pavucontrol package from this module and
  #   desktop/default.nix. Re-add pavucontrol only if a call site
  #   actually needs a GUI mixer.
  home.file.".local/bin/volume-notify.sh" = {
    executable = true;
    text = ''
      #!/usr/bin/env bash
      # Desktop volume-key notification (laptop function-keys.nix:66-81
      # was the only place with notify; desktop binds had none).
      OUT=$(wpctl get-volume @DEFAULT_AUDIO_SINK@)
      VOLUME=$(printf '%s\n' "$OUT" | awk '{printf "%d", $2 * 100}')
      if printf '%s\n' "$OUT" | grep -q MUTED; then
        ${pkgs.libnotify}/bin/notify-send -t 1000 "Volume" "Muted"
      else
        ${pkgs.libnotify}/bin/notify-send -t 1000 -h int:value:"$VOLUME" "Volume" "Current: $VOLUME%"
      fi
    '';
  };
}
