# Desktop Modules Validation Report

> [!WARNING]
> **Status as of 2026-12-10: validation rerun IN PROGRESS. Builds are NOT
> claimed to pass yet.** All 5 configurations evaluated successfully
> historically, but the 4 desktop builds previously failed (see below).
> The portable store has since been repaired and a sequential
> eval+build rerun is in progress; update this report only from its logs.

## Overview

Desktop environment modules:

- `modules/home/desktops/plasma.nix` (KDE Plasma, Home Manager)
- `modules/home/desktops/openbox.nix` (Openbox WM, Home Manager)
- `modules/home/desktops/dwm.nix` (dwm/dmenu/st, Home Manager)
- `modules/home/desktop/` (existing Hyprland Home Manager config, default)
- `modules/system/desktops/{hyprland,plasma,openbox,dwm}.nix` (NixOS side,
  selected by `flake.nix` — see "Scope" below)

## Validation Commands (actual wrapper invocation)

Bare `nix-instantiate --eval` snippets previously shown here were not the
real validation path. Use the portable wrapper:

```bash
W=/tmp/stamno-nix-portable/nix-portable
for a in desktop-hyprland desktop-plasma desktop-openbox desktop-dwm laptop; do
  $W nix --extra-experimental-features 'nix-command flakes' eval \
    ".#nixosConfigurations.$a.config.system.build.toplevel" \
    > "/tmp/validate-$a.eval.log" 2>&1
  $W nix --extra-experimental-features 'nix-command flakes' build \
    ".#nixosConfigurations.$a.config.system.build.toplevel" \
    --no-link --print-out-paths \
    > "/tmp/validate-$a.build.log" 2>&1
done
```

Logs: `/tmp/validate-<a>.eval.log`, `/tmp/validate-<a>.build.log`.
Historical eval evidence: `/tmp/final-eval-*-final.log`.

## Per-Config Results

| Configuration | Eval | Build |
|---|---|---|
| `desktop-hyprland` | ✅ PASS (historical, `/tmp/final-eval-*-final.log`) | ❌ Previously FAILED — see failure history; rerun in progress, not yet claimed |
| `desktop-plasma` | ✅ PASS (historical) | ❌ Previously FAILED (common cascade); rerun in progress |
| `desktop-openbox` | ✅ PASS (historical) | ❌ Previously FAILED (common cascade); rerun in progress |
| `desktop-dwm` | ✅ PASS (historical) | ❌ Previously FAILED (common cascade); rerun in progress |
| `laptop` | ✅ PASS (historical) | ⏳ Pending rerun; no build pass claimed |

### Previous build failures (two distinct causes)

1. **Common cascade (all 4 desktop builds):** a phantom
   `bash-5.3p20` store path (`1cyiaq51…`, registered but not realised)
   broke the `NetworkManager.conf` builder, cascading into `etc.drv`
   failure. **Store since repaired** by realising `bash-static` and
   `bash-5.3p20`.
2. **Hyprland timeout (separate, earlier):** the Hyprland build also hit
   `status=124` (timeout) on an earlier attempt. This is distinct from
   the common cascade above and must be reported separately.

## Scope — What Was Actually Edited

Earlier versions of this report incorrectly claimed "`flake.nix`
untouched" and "no system modules edited". Corrected scope:

| File / area | Status | Notes |
|---|---|---|
| `flake.nix` | Modified | `mkSystem hostname desktopEnvironment:` selects `./modules/system/desktops/${desktopEnvironment}.nix`; defines `desktop-hyprland`, `desktop-plasma`, `desktop-openbox`, `desktop-dwm`, `laptop` |
| `modules/system/**` | Modified/created | Incl. `modules/system/desktops/{hyprland,plasma,openbox,dwm}.nix`; do not claim untouched |
| `modules/home/desktops/plasma.nix` | Created | KDE Plasma HM config; `okteta` removed → uses `libsForQt5.qtstyleplugin-kvantum` |
| `modules/home/desktops/openbox.nix` | Created | Openbox HM config (rc.xml, menu.xml, tint2, picom) |
| `modules/home/desktops/dwm.nix` | Created | Custom dwm/dmenu/st via `postPatch`; 0 tabs |
| `modules/theme-colors.nix` | Modified | Monochrome palette (see below) |
| `home/stamno/default.nix` | Modified | `desktopEnvironment` param + conditional import |

### Custom dwm / dmenu / st (dwm.nix)

- `customDwm`: `pkgs.dwm.overrideAttrs`, `postPatch` copies
  `pkgs.writeText "dwm-config.h" dwmConfigText` to `config.h`.
- `customDmenu`: `pkgs.dmenu.overrideAttrs`, `postPatch` copies
  `pkgs.writeText "dmenu-config.h" dmenuConfigText` to `config.h`.
- `customSt`: `pkgs.st.overrideAttrs`, `postPatch` copies
  `pkgs.writeText "st-config.h" stConfigText` to `config.h`, where
  `stConfigText` is embedded in `dwm.nix`. There is **no** repo
  `st-config.h` file (likewise the `writeText` names above are store
  file names, not repo files).

Earlier "no patch references / vanilla dwm" claims were false and are
removed.

## Static Checks Still Accurate

- No `services.` references in `modules/home/desktops/` (grep: no matches).
- `dwm.nix` contains 0 tab characters.
- `modules/theme-colors.nix`: `magenta`, `cyan`, `brightMagenta`,
  `brightCyan` all `"#9aa3a5"`.
- `home/stamno/default.nix`: `desktopEnvironment ? "hyprland"` and
  conditional import `../../modules/home/desktops/${desktopEnvironment}.nix`
  (hyprland → existing `modules/home/desktop/`).

## Validation Checklist

- [x] All desktop modules created
- [x] Home Manager attributes only in `modules/home/desktops/` (no `services.*`)
- [x] theme-colors.nix monochrome palette
- [x] default.nix `desktopEnvironment` parameter + conditional imports
- [x] All 5 configurations eval PASS (historical `/tmp/final-eval-*-final.log`)
- [x] dwm.nix has no tabs
- [x] flake.nix and modules/system/** edits documented (corrected scope)
- [ ] Desktop builds PASS — previous attempts failed (cascade/timeout
      above); sequential rerun in progress as of 2026-12-10, results
      pending in `/tmp/validate-<a>.build.log`

## Summary

Three new Home Manager desktop modules plus NixOS-side desktop modules
and flake wiring were implemented. The monochrome palette, conditional
imports, and no-`services.*` properties hold. Evaluation passed for all
5 configurations historically; builds previously failed for the reasons
above and are **not** claimed passing until the in-progress rerun
completes. Select a DE via `desktopEnvironment` when importing
`home/stamno/default.nix`, or build a `nixosConfigurations.<a>` output
via the wrapper commands above.
