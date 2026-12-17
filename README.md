<div align="center">

# Hyprland

**A Lua-configured Hyprland session for NixOS, started by UWSM, shelled by DankMaterialShell.**

[![Hyprland main](https://img.shields.io/badge/Hyprland-main_@_7ebf13a-58E1FF?style=flat-square)](https://github.com/hyprwm/Hyprland/commit/7ebf13abb3c391604c60c9f627c7a403bcec8d17)
[![Config](https://img.shields.io/badge/config-Lua-2C2D72?style=flat-square&logo=lua&logoColor=white)](https://wiki.hypr.land)
[![Cachix](https://img.shields.io/badge/cache-hyprland.cachix.org-5277C3?style=flat-square&logo=nixos&logoColor=white)](https://hyprland.cachix.org)

</div>

A NixOS module that turns on Hyprland (with UWSM and XWayland) from
Hyprland's own flake, and writes the whole user config in Lua through
home-manager: settings, binds, rules, scratchpads, per-monitor workspaces and
the DMS integration. It is the `flakes/hyprland` submodule of
[viicslen-nix/nixos](https://github.com/viicslen-nix/nixos).

## Use it

```nix
inputs.hyprland = {
  url = "github:viicslen-nix/hyprland";
  inputs.nixpkgs.follows = "nixpkgs";
  # Never make hyprland-git follow nixpkgs: it voids the binary cache.
};

# a NixOS module, with home-manager loaded
imports = [inputs.hyprland.nixosModules.default];
modules.desktop.hyprland.enable = true;
```

> [!IMPORTANT]
> Hyprland is pinned to `7ebf13a` on main and comes from hyprland.cachix.org.
> On a machine not yet rebuilt with that cache, pass it on the first rebuild,
> or Hyprland builds from source:
>
> ```text
> --option extra-substituters https://hyprland.cachix.org
> --option extra-trusted-public-keys hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc=
> ```

## Options

All under `modules.desktop.hyprland`:

| Option | Default | What |
| --- | --- | --- |
| `enable` | `false` | Hyprland, gnome-keyring, Adwaita themes |
| `terminal`, `browser`, `editor`, `fileManager`, `passwordManager` | `null` | Apps the binds launch; `null` falls back to `modules.functionality.defaults.<name>`, else no bind |
| `portals.enable` | `true` | Configure `xdg.portal` |
| `portals.backend` | `"gtk"` | `"gtk"`, `"gnome"` or `"qt"`, beside the hyprland portal |
| `portals.extraBackends` | `[]` | More backends |
| `portals.xdgOpenUsePortal` | `true` | `xdg-open` through the portal |
| `hyprVariables` | `XDG_*` desktop vars | Environment for Hyprland only |
| `globalVariables` | Wayland vars | Environment for **every** session, niri included |
| `layout` | `"dwindle"` | `"dwindle"`, `"master"` or `"scrolling"` (niri-like) |
| `hyprsplit.enable` | `true` | Per-monitor workspaces |

Set a variable to `null` (`lib.mkForce null`) to drop a default. Monitors go
in `wayland.windowManager.hyprland.settings.monitor`; the flake adds a
`preferred`/`auto` catch-all.

## Session

| Piece | Source |
| --- | --- |
| Startup | `hyprland.start` hook: `uwsm finalize`, gnome-keyring, `desktop-shell.target` |
| Shell | Whatever binds to `desktop-shell.target` (the root repo's desktop shell module) |
| Polkit, idle, lock, wallpaper, clipboard, OSD | DMS; this flake runs none of its own |
| DMS binds and runtime Lua includes | Only while `modules.desktop.shell` is `"dms"` or unset |

home-manager writes `~/.config/hypr/hyprland.lua`, `scratchpads.lua`, and
the hyprsplit files when enabled.

## Keybinds

`Mod` is Super. They mirror the niri flake's keymap. Hyprland fires **every**
bind that matches a combo, so each combo may exist in only one file:
`config/binds/`, `config/plugins/hyprsplit.nix`,
`components/session/scratchpads.nix`, `components/ui/{dms,workspaces}`.

<details>
<summary><b>Core</b> — <code>config/binds/default.nix</code></summary>

| Keys | Action |
| --- | --- |
| `Mod+Q` / `Mod+F` / `Mod+Shift+F` | Close / maximize / fullscreen |
| `Mod+T` / `Mod+P` | Toggle floating / pin |
| `Mod+R` | dwindle: toggle split; scrolling: cycle column widths |
| `Mod+Ctrl+Space` | Toggle group |
| `Mod+H/J/K/L` | Focus |
| `Mod+Tab`, `Mod+Shift+Tab` | Next/previous window |
| `Mod+Up/Down`, `Mod+Ctrl+H/L` | Previous/next workspace |
| `Mod+1…0`, `Mod+Shift+1…0` | Go to / send to workspace |
| `Mod+Shift+H/L` | Focus monitor |
| `Mod+Shift+Alt+H/J/K/L` | Move workspace to monitor |
| `Mod+W` / `Mod+Shift+W` / `Mod+Z` | Menus: focus / move / resize |
| `Mod+A` | App menu |
| `Mod+Return` / `Mod+B` / `Mod+E` | Terminal / browser / file manager |
| `Ctrl+Shift+Space` | Password manager quick access |
| `Mod+LMB` / `Mod+RMB` | Move / resize window |

With hyprsplit, the digit binds act on this monitor's workspaces and `Mod+G`
grabs stranded windows.

</details>

<details>
<summary><b>Screenshots, recording, scratchpads, DMS</b></summary>

| Keys | Action |
| --- | --- |
| `Mod+Shift+S` | Screenshot menu: save, copy, Flameshot, Satty |
| `Mod+Ctrl+S` / `Mod+Ctrl+Shift+S` | Save and copy window / monitor |
| `Mod+Shift+R` | Recording menu (wl-screenrec) |
| `Mod+X` / `Mod+Shift+X` | Minimize (floating first with Shift); on a special workspace, restore |
| `Mod+Ctrl+X` | Show/hide minimized windows |
| `Mod+Ctrl+T` / `Mod+Ctrl+V` | Terminal / volume scratchpad |
| `Mod+S` | Scratchpad menu (Bluetooth, Ferdium, Obsidian, Messages, WhatsApp, Gemini, ChatGPT) |
| `Mod+D` | `hyprflows` submap: `1` opens a preset workspace set |
| `Mod+Space` / `Mod+V` / `Mod+Comma` | DMS launcher / clipboard / settings |
| `Mod+N` / `Mod+Shift+N` / `Mod+Y` | Notifications / notepad / wallpapers |
| `Mod+M`, `Ctrl+Alt+Delete` | Process list |
| `Mod+Ctrl+Tab` / `Mod+Ctrl+Shift+L` | Overview / lock |
| `Mod+Ctrl+Shift+R` | Restart `dms.service` |

Screenshots land in `~/Pictures/Screenshots`, recordings in
`~/Videos/Recordings`. Media, volume and brightness keys also work while
locked.

</details>

## Working on it

```sh
nix fmt          # deadnix, statix, alejandra
just check       # nix flake check: evaluates a minimal system, no build
```

The flake check does not validate the Lua. To check it against the real
compositor, copy the config out of the store first, since `require()` cannot
follow the symlinks:

```sh
d=$(mktemp -d)
cp -rL ~/.config/hypr "$d/"
XDG_CONFIG_HOME="$d" Hyprland --verify-config -c "$d/hypr/hyprland.lua"
```

It prints `config ok`. Outside a session, also set
`XDG_RUNTIME_DIR=$(mktemp -d)`.

[`docs/context/`](docs/context/README.md) explains the pin, `uwsm finalize`,
hyprsplit as Lua and the end of pyprland. Read it before changing anything.
After an input bump, run `nix flake update hyprland` in the root repo, since
hosts build the root lock's pins.
