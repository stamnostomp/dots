# Desktop Modules - Changes Summary

> [!WARNING]
> **Status as of 2026-12-10: sequential validation rerun IN PROGRESS.**
> All 5 evals PASS (historical `/tmp/final-eval-*-final.log`); the 4
> desktop builds previously FAILED and are **not** claimed passing yet.

## Files Changed (corrected scope)

### Created

1. **`modules/home/desktops/plasma.nix`** - KDE Plasma Home Manager config.
   `okteta` removed; uses `libsForQt5.qtstyleplugin-kvantum`.
2. **`modules/home/desktops/openbox.nix`** - Openbox WM Home Manager config.
3. **`modules/home/desktops/dwm.nix`** - Custom dwm/dmenu/st (see below), 0 tabs.
4. **`modules/system/desktops/{hyprland,plasma,openbox,dwm}.nix`** - NixOS-side
   desktop modules selected from `flake.nix`.

### Modified

1. **`flake.nix`** - Was edited (earlier "untouched" claim was false):
   `mkSystem` picks `./modules/system/desktops/${desktopEnvironment}.nix`;
   defines `desktop-hyprland`, `desktop-plasma`, `desktop-openbox`,
   `desktop-dwm`, `laptop`.
2. **`modules/system/**`** - Was edited (earlier "no edits" claim was
   false), incl. the system desktop modules above.
3. **`modules/theme-colors.nix`** - Monochrome palette:
   `magenta` = `#8f6f8f`, `cyan` = `#528b8b`, `brightMagenta` = `#8181a6`, `brightCyan` = `#87ceeb`.
4. **`home/stamno/default.nix`** - `desktopEnvironment` parameter
   (default `"hyprland"`) + conditional import
   `../../modules/home/desktops/${desktopEnvironment}.nix`.
5. **`docs/VALIDATION.md`** - Validation report (this correction).

### Custom dwm / dmenu / st (`dwm.nix`, via `postPatch`)

- dwm: `pkgs.writeText "dwm-config.h" dwmConfigText` → `config.h`
- dmenu: `pkgs.writeText "dmenu-config.h" dmenuConfigText` → `config.h`
- st: embedded `stConfigText` in `dwm.nix` →
  `pkgs.writeText "st-config.h" stConfigText` → `config.h`
  (no repo `st-config.h` file exists)

(Earlier "no patch references / vanilla dwm" claims were false.)

## Per-DE Keybinding & Theme Decisions

### Plasma (KDE)
- **Theme:** Breeze (GTK), KDE native (Qt); kvantum qtstyleplugin (above)
- **Colors:** Monochrome palette via kdeglobals
- **Keybindings:** KDE defaults (not customized)

### Openbox
- **Theme:** Sourcerer (Breeze-Dark GTK fallback)
- **Colors:** Sourcerer palette (accent cyan #528b8b)
- **Keybindings:** Super+Return → Terminal; Super+d → dmenu;
  Super+Shift+q → Close; Super+Arrow → Move; Super+1-9 → Desktops

### dwm
- **Theme:** Sourcerer (Breeze-Dark GTK fallback)
- **Colors:** Sourcerer palette (magenta #8f6f8f, cyan #528b8b)
- **Keybindings:** Super+Return → Terminal; Super+d → dmenu;
  Super+Shift+q → Close; Super+h/j/k/l → Focus/move; Super+1-9 → Desktops

## Validation Status

Wrapper (actual invocation; bare `nix-instantiate` snippets removed):

```bash
W=/tmp/stamno-nix-portable/nix-portable
$W nix --extra-experimental-features 'nix-command flakes' eval \
  ".#nixosConfigurations.<a>.config.system.build.toplevel" \
  > /tmp/validate-<a>.eval.log 2>&1
$W nix --extra-experimental-features 'nix-command flakes' build \
  ".#nixosConfigurations.<a>.config.system.build.toplevel" \
  --no-link --print-out-paths > /tmp/validate-<a>.build.log 2>&1
```

| Configuration | Eval | Build |
|---|---|---|
| `desktop-hyprland` | ✅ PASS (historical) | ❌ Previously FAILED; rerun in progress |
| `desktop-plasma` | ✅ PASS (historical) | ❌ Previously FAILED; rerun in progress |
| `desktop-openbox` | ✅ PASS (historical) | ❌ Previously FAILED; rerun in progress |
| `desktop-dwm` | ✅ PASS (historical) | ❌ Previously FAILED; rerun in progress |
| `laptop` | ✅ PASS (historical) | ⏳ Pending rerun |

**Previous failures (distinct):** (1) common cascade — phantom
`bash-5.3p20` store path `1cyiaq51…` broke `NetworkManager.conf` →
`etc.drv` (store since repaired by realising `bash-static` +
`bash-5.3p20`); (2) Hyprland earlier `status=124` timeout, separate
from the cascade. Do not claim builds pass until the rerun completes.

Still accurate: no `services.*` in `modules/home/desktops/`; dwm.nix
0 tabs; monochrome palette above; `default.nix` `desktopEnvironment`
+ conditional import.

## Usage

```nix
import ./home/stamno/default.nix {
  desktopEnvironment = "plasma";  # or "openbox" or "dwm"
}
```

Default `"hyprland"` uses existing `modules/home/desktop/`. Full-system
builds use the flake outputs/commands above.
