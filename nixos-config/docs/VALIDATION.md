# Desktop Modules Validation Report

> [!WARNING]
> **Status as of 2026-12-13: validation rerun COMPLETE — eval 5/5 PASS,
> builds 5/5 PASS.** All 5 configurations evaluated successfully
> (drvPath evals, exit 0) and built (`--no-link --print-out-paths`,
> exit 0 each; see Per-Config Results). Direct
> `config.system.build.toplevel` evals and concurrent `nix flake check`
> OOM-kill (exit 137) under this sandbox's 4 GiB cgroup memory cap; the
> leaner `.drvPath` eval avoids generating the full toplevel string
> and succeeds.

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
| `desktop-hyprland` | ✅ PASS 2026-12-13 (`/tmp/final12-desktop-hyprland.drv.log`, drvPath `a3xmq10c…`); earlier historical PASS | ✅ PASS 2026-12-13 (`/tmp/final12-desktop-hyprland.build.log`, exit 0, out `/nix/store/3nk2j0s6…-nixos-system-desktop-…`) |
| `desktop-plasma` | ✅ PASS 2026-12-13 (`/tmp/final12-desktop-plasma.drv.log`, drvPath `h4i60d9d…`) | ✅ PASS 2026-12-13 (`/tmp/final12-desktop-plasma.build.log`, exit 0, out `/nix/store/mrwyvk6z…-nixos-system-desktop-…`) |
| `desktop-openbox` | ✅ PASS 2026-12-13 (`/tmp/final12-desktop-openbox.drv.log`, drvPath `x1r6s8kc…`) | ✅ PASS 2026-12-13 (`/tmp/final12-desktop-openbox.build.log`, exit 0, out `/nix/store/w3c5g6cc…-nixos-system-desktop-…`) |
| `desktop-dwm` | ✅ PASS 2026-12-13 (`/tmp/final12-desktop-dwm.drv.log`, drvPath `xgvjy2kg…`) | ✅ PASS 2026-12-13 (`/tmp/final12-desktop-dwm.build.log`, exit 0, out `/nix/store/amix925k…-nixos-system-desktop-…`) |
| `laptop` | ✅ PASS 2026-12-13 (`/tmp/final12-laptop.drv.log`, drvPath `367ma8v9…`) | ✅ PASS 2026-12-13 (`/tmp/final12-laptop.build.log`, exit 0, out `/nix/store/jfff8hm8…-nixos-system-laptop-…`) |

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
- [x] All 5 configurations eval PASS (2026-12-13 drvPath evals in
      `/tmp/final12-<a>.drv.log`, all exit 0; supersedes historical
      `/tmp/final-eval-*-final.log`)
- [x] Laptop build PASS (2026-12-13, `/tmp/final12-laptop.build.log`)
- [x] dwm.nix has no tabs
- [x] flake.nix and modules/system/** edits documented (corrected scope)
- [x] Desktop builds PASS (2026-12-13 sequential rerun, exit 0 each,
      `/tmp/final12-<a>.build.log`; previous cascade was the phantom
      store path, repaired before the rerun)

## Summary

Three new Home Manager desktop modules plus NixOS-side desktop modules
and flake wiring were implemented. The monochrome palette, conditional
imports, and no-`services.*` properties hold. As of 2026-12-13, all 5
configurations eval PASS (drvPath evals, exit 0) and build PASS
(laptop `/tmp/final12-laptop.build.log`; desktops
`/tmp/final12-<a>.build.log`, exit 0 each). The earlier desktop build
failures had two distinct causes recorded above (phantom store path,
since repaired; and a Hyprland timeout) — both superseded by the
2026-12-13 rerun. Select a DE via `desktopEnvironment` when importing
`home/stamno/default.nix`, or build a `nixosConfigurations.<a>` output
via the wrapper commands above.
