<h1 align="center">🖤 Noctilucent</h1>

<p align="center">
  A pure-black restyle (formerly "Tide Island Black") of <a href="https://github.com/enhaoswen/Tide-island">Tide Island</a>, the
  Quickshell dynamic island for Hyprland and niri, with a palette you can drive from your wallpaper.
</p>

<p align="center">
  <img alt="License" src="https://img.shields.io/badge/license-GPL--3.0-blue?style=for-the-badge">
  <img alt="Quickshell" src="https://img.shields.io/badge/Quickshell-0.3%2B-5e81ac?style=for-the-badge">
  <img alt="Hyprland" src="https://img.shields.io/badge/Hyprland-supported-58e1ff?style=for-the-badge">
  <img alt="niri" src="https://img.shields.io/badge/niri-supported-f5c2e7?style=for-the-badge">
</p>

> [!IMPORTANT]
> **This is a modified version of Tide Island, not the original project.**
>
> Original work: [Tide Island](https://github.com/enhaoswen/Tide-island) by
> [enhaoswen](https://github.com/enhaoswen), licensed GPL-3.0.
> This fork is licensed GPL-3.0 too, and the original `LICENSE` file is unchanged.
> Changes made on 2026-11-28: restyled colour tokens and panel surface, a palette file read at
> runtime, a matugen template, an installer script, a reworked settings app, a few optional extras
> (listed below) and this README.
> Everything that makes the island work is upstream's work. Bugs introduced by my changes are mine,
> not his.

> [!WARNING]
> **Untested.** None of this has been compiled or run yet. Expect build errors and rough edges, and
> read the code before you install it on a machine you care about.

---

## What this is

Noctilucent is a small widget that sits at the top of the screen as a pill and opens into panels:
clock, music, control centre with notifications, app launcher, clipboard history, calendar, wallpaper
picker, power menu, workspace overview and lock screen. It also ships a settings app.

The fork changes how it looks: solid black surfaces, one periwinkle accent, and a palette that can be
regenerated from the wallpaper. Layout, animations and the existing IPC commands are upstream's.

## Renamed: tide-island is now noctil

Noctilucent used to install as `tide-island`. The names you use from the shell changed:

| Before | Now |
| --- | --- |
| `/usr/bin/tide-island` | `/usr/bin/noctil` |
| `/usr/bin/tide-island-config-app` | `/usr/bin/noctil-config-app` |
| `/usr/bin/tide-island-spotify-setup` | `/usr/bin/noctil-spotify-setup` |
| `/usr/share/tide-island` | `/usr/share/noctil` |
| `tide-island.service` | `noctil.service` |
| `~/.config/tide-island` | `~/.config/noctil` |
| IPC target `tide` | IPC target `noctil` |

Binds change from `... -p /usr/share/tide-island call tide <function>` to:

```lua
hl.bind("SUPER + B", hl.dsp.exec_cmd("/usr/bin/quickshell ipc --any-display -p /usr/share/noctil call noctil toggleBarSwitcher"))
```

The installer stops and disables the old `tide-island.service`, removes the old files after the new
ones are in place, offers to copy `~/.config/tide-island` to `~/.config/noctil`, and offers to point an
existing `[templates.tide-island]` matugen block at the new folder. The launcher also copies the old config
folder once on first start if the new one is missing. Your own hyprland binds are not touched: update them by
hand. To update, run the install command again.

## What changed from upstream

- **Look.** Every colour comes from a palette (`StyleTokens`), with solid black panels by default.
- **Palette file.** Colours load from `~/.config/noctil/palette.json` and reload while the shell
  runs, so a new wallpaper repaints the island without a restart.
- **Matugen template.** `matugen/tide-island.json` maps Material You roles onto the palette tokens.
- **Control center.** 2x2 tiles (Wi-Fi, Focus, Bluetooth, Night Light), accent sliders, notifications
  built in (the separate notification panel is gone), a header with time and battery, and icons drawn
  natively in QML, so no Nerd Font is needed there.
- **Island.** Default width `100` instead of `140` (height stays `38`). The workspace-change and
  charging pop-ups are removed. Bar styles (tide, music, minimal) follow the transparency and blur
  settings.
- **Settings app.** Restyled, with pages regrouped: Tools (capture, volume/brightness pill,
  recorder), Media inside General, and a new Notifications page.
- **Fonts.** Default text fonts are SF Pro, see [Fonts](#fonts).
- **Installer script.** `install-tide-island-black.sh` walks through dependencies, build and matugen,
  asking before each step. It does not touch your Hyprland config.

Optional additions, all off or inert until you use them, with defaults unchanged:

- **Screen recorder.** An island panel driven by `scripts/recorder.sh` (gpu-screen-recorder). IPC
  target `recorder`: `toggle`, `toggleRecording`, `start`, `stop`, `pause`, `show`, `open`, `close`.
- **Screenshot and colour picker.** `scripts/capture.sh` (grim, slurp, hyprpicker). IPC target
  `capture`: `region`, `screen`, `window`, `pick`.
- **Volume and brightness pill.** A slider pill, off by default (`osdEnabled`, `osdPosition`,
  `osdTimeout`). The island's own indicator stays as it was unless you turn this on.
- **Notification options.** `notificationPopups` and `notificationTimeout`.
- **Minimal bar modules.** The Minimal bar style (Bar switcher) puts capsules either side of the
  clock pill. Besides the workspace dots and the cava bars, the right capsule holds:

  | Module | Setting | Default |
  | --- | --- | --- |
  | Battery | always on | level as a segmented bar, icon from the icon theme, charging in the accent colour |
  | System tray | `barTrayEnabled` | on; hidden while the tray is empty, `+N` opens the rest |
  | Now playing | `barNowPlayingEnabled` | off; artist and title, scrolling only when it does not fit |
  | Network speed | `barNetworkEnabled` | off; down and up rates, hidden again a few seconds after traffic stops |
  | Recording dot | `barRecordingEnabled` | on; only visible while a recording runs |

  The four switches are in Settings > Appearance > Minimal bar. Tray icons come from Quickshell's
  own tray service, so no extra daemon is involved.

No keybinds are added or changed. The bind form is the one shown above, for example
`... call capture region` or `... call recorder toggle`.

The narrower default island width only applies when `~/.config/noctil/userconfig.json` has no
`islandWidth` entry. If you already ran upstream, that file has `"islandWidth": 140` in it and the
saved value wins; change it to `100` (or delete the key) to pick up the new default. An old
`islandShowWorkspaceOnAutoHide` entry is ignored.

## Requirements

- Hyprland or niri on Wayland
- Quickshell 0.3.0 or newer
- Qt 6.6 or newer, plus a C++ toolchain (CMake, Ninja, a compiler)
- Optional, for the extras: `grim`, `slurp`, `hyprpicker`, `jq` (capture), `gpu-screen-recorder`
  (recorder), `matugen` and `hellwal` (palette from wallpaper)
- Optional: SF Pro, see [Fonts](#fonts)

On Arch the dependencies are:

```bash
sudo pacman -S --needed base-devel git cmake ninja pkgconf \
  qt6-base qt6-declarative qt6-websockets qt6-5compat qt6-wayland \
  qt6-connectivity qt6-svg wireplumber pipewire dbus xdg-utils libpulse \
  brightnessctl upower bluez bluez-utils cliphist wl-clipboard
yay -S quickshell
```

## Install

### With the script

```bash
curl -fsSL https://raw.githubusercontent.com/ivoryqi/noctilucent/main/bootstrap.sh | bash
```

That downloads the repository into a temporary directory and runs the installer from there, then
deletes the temporary copy. Pass flags through `bash -s --`, for example a dry run first:

```bash
curl -fsSL https://raw.githubusercontent.com/ivoryqi/noctilucent/main/bootstrap.sh \
  | bash -s -- --dry-run
```

Piped into `bash`, standard input is the script itself, so the installer's questions are read from
the terminal directly. If there is no terminal at all (a cron job, a CI step, some SSH setups) it
stops with an error unless you pass `--yes`.

Or clone and run it in place:

```bash
git clone https://github.com/ivoryqi/noctilucent.git
cd noctilucent
bash install-tide-island-black.sh
```

It walks through three steps and asks before each one. Pressing Enter skips a step. Run it with
`bash` (or `chmod +x install-tide-island-black.sh` first if you prefer `./`):

1. **Dependencies.** The pacman list above, and quickshell from the AUR if it is missing.
2. **Build and install.** Runs the project's own `install.sh --skip-deps --force --no-service`,
   which builds with CMake and installs into `/usr` with sudo.
3. **Matugen.** Copies the palette template to `~/.config/noctil/matugen-template.json`, adds a
   `[templates.noctil]` block to `~/.config/matugen/config.toml`, and can run matugen on a
   wallpaper you name.

The script does not edit your Hyprland config. Add the autostart line yourself, see
[Autostart](#autostart).

Flags: `--yes` to answer yes everywhere (needed when there is no terminal), `--dry-run` to print
commands without running them, `--uninstall` to remove the installed files, `--help` for the list.

The script only knows Arch package names. On another distribution, install the requirements
yourself and run the build step directly.

### By hand

```bash
git clone https://github.com/ivoryqi/noctilucent.git
cd noctilucent
./install.sh --skip-deps --force
systemctl --user enable --now noctil.service
```

Notes on the manual route:

- Upstream's `install.sh` refuses Arch by default and points at the AUR package. `--force` is its own
  escape hatch for building from a checkout.
- If the AUR `tide-island` package is installed, remove it first (`sudo pacman -Rns tide-island`).
  The installer refuses to run while pacman owns that package, and both write into `/usr`.
- If `/usr/bin/quickshell` exists, it is used as-is whatever version it is. Add
  `--force-build-quickshell` to build the pinned v0.3.0 instead, which needs the full Qt and Wayland
  development packages.
- `--skip-deps --force` installs outside pacman's ownership, so removal is
  `sudo ./install.sh --uninstall`, not `pacman -R`.

## Autostart

Use one, not both:

```bash
systemctl --user enable --now noctil.service
```

or add it to your Hyprland config yourself. Hyprland's config is Lua in current versions
(`~/.config/hypr/hyprland.lua`), and apps are started from the `hyprland.start` event:

```lua
hl.on("hyprland.start", function() hl.exec_cmd("noctil") end)
```

Add that line anywhere at the top level of the file and reload (`hyprctl reload`, or log out and back
in). `hl.exec_cmd` runs the command asynchronously, so no `&` or `disown` is needed.

If you are still on the older `hyprland.conf`, the equivalent line is:

```conf
exec-once = noctil
```

Current Hyprland documentation only describes `hyprland.lua`; `hyprland.conf` is the old format and
is kept here as a fallback. If both files exist, Hyprland uses the Lua one, so put the hook there.

## Matugen

The island reads a flat JSON palette and watches it. Matugen writes that file from the wallpaper.

Add to `~/.config/matugen/config.toml`:

```toml
[templates.noctil]
input_path = '~/.config/noctil/matugen-template.json'
output_path = '~/.config/noctil/palette.json'
```

Then run matugen the way you already do, for example:

```bash
matugen image ~/wallpapers/forest.png
```

`~/.config/noctil/palette.json` is rewritten and a running island picks the new colours up on
its own. The template maps `surface` to panels and rows, `on_surface` and `on_surface_variant` to
text, `outline` and `outline_variant` to borders and disabled controls, `primary` to the accent,
`primary_container` to the pressed accent, `error` to destructive controls, `tertiary` to success and
`secondary` to warning.

### From the wallpaper picker

The picker runs the colour tools itself, so changing the wallpaper from the island also repaints
the island. Both run by default and can be switched off in Settings > Appearance > Wallpaper:

- **Hellwal** runs `hellwal -i <wallpaper>` first, for anything built from hellwal templates.
- **Matugen** runs `matugen image <wallpaper> -m dark --source-color-index 1 --json hex` after it,
  maps the scheme it prints onto the island tokens, and writes `~/.config/noctil/palette.json` last,
  so the island ends up on matugen's colours. Your own templates in
  `~/.config/matugen/config.toml` render in that same run, so the terminal side updates too, and the
  `[templates.noctil]` block above becomes optional.

`--source-color-index` is not optional in practice: without it matugen asks on the terminal which
colour to use as the source, and a run started from the island has no terminal to answer, so it
fails silently. `0` is the most dominant colour in the image, `1` the second most dominant, up to
`3`. Set it with `wallpaperMatugenSourceColorIndex` in `userconfig.json`; the default is `1`.

Both run only after `awww` accepted the new image. Each step stands alone: a missing or failing
hellwal is reported on stderr and matugen still runs, a missing matugen is reported and the
wallpaper change itself still succeeds. `wallpaperMatugenMode` in `userconfig.json` takes `light`
for the light scheme; the default is `dark`.

To do the same by hand, without changing the wallpaper:

```bash
# palette for the wallpaper that is showing now
python3 /usr/share/noctil/scripts/wallpaper-colors.py "$(awww query | sed -n 's/.*image: //p')"

# or name the file yourself, then look at what it wrote
python3 /usr/share/noctil/scripts/wallpaper-colors.py ~/wallpapers/forest.png
jq . ~/.config/noctil/palette.json

# a different colour out of the image, and the raw matugen call it runs
python3 /usr/share/noctil/scripts/wallpaper-colors.py ~/wallpapers/forest.png --source-color-index 0
matugen image ~/wallpapers/forest.png -m dark --source-color-index 1 --json hex
```

It is also in the checkout as `scripts/wallpaper-colors.py`, so it runs from there without being
installed. `--no-matugen`, `--no-hellwal`, `--mode light`, `--source-color-index <0-3>` and
`--palette <path>` are optional.

## Palette

Path: `~/.config/noctil/palette.json`. Set `TIDE_ISLAND_PALETTE` to use a different file.

The file is one flat JSON object of token name to colour. Colours are `#RRGGBB` or `#AARRGGBB`. Keys
the shell does not know are ignored, and tokens the file leaves out keep the built-in black values,
so a partial palette is fine.

```json
{
  "panel": "#0f1116",
  "module": "#16181f",
  "cardFillActive": "#232733",
  "textPrimary": "#e6e8ef",
  "textSecondary": "#9a9da8",
  "accent": "#8ab4ff",
  "danger": "#ff6b6b"
}
```

The tokens that carry most of the look:

| Token | Used for | Built-in |
| --- | --- | --- |
| `panel` | panels and the pill | `#000000` |
| `module`, `moduleHover` | rows and cards | `#101113`, `#1b1c1f` |
| `cardFillActive`, `cardFillHover` | selected and hovered rows | `#2a2d2e`, `#1f2023` |
| `track` | slider tracks | `#15161a` |
| `prompt`, `input`, `inputBorder` | search and input fields | `#121316`, `#0e0f11`, `#26282c` |
| `textPrimary`, `textSecondary` | primary and secondary text | `#e2e4ec`, `#98959a` |
| `textTertiary` to `textDisabled` | dimmer text levels | `#6f6d74` to `#5c5a61` |
| `accent`, `accentPressed`, `accentSoft` | switches, sliders, highlights | `#78a3f2`, `#5b86d8`, `#a9c0f7` |
| `success`, `warning`, `danger` | status colours | `#34c759`, `#ffcc00`, `#ff3b30` |
| `overviewCard`, `workspaceCell` | workspace overview | `#ee0b0c0e`, `#ff101113` |

The full list is the set of colour properties in `backend/StyleTokensBackend.h`; radii and animation
durations stay fixed.

## Fonts

The default text, hero and time fonts are SF Pro (`SF Pro Text` for body text, `SF Pro Display` for
headings and the clock). If a family is not installed the shell falls back to `SF Pro`, then
`Inter`, then the system sans. The icon font (`JetBrainsMono Nerd Font` by default) is a separate
setting and is not affected.

SF Pro is Apple's font and is **not included** in this repository. Its licence does not allow
redistribution, so install it yourself. On Arch the AUR package `apple-fonts` downloads it from Apple:

```bash
yay -S apple-fonts
fc-cache -f
```

Its PKGBUILD installs the SF Pro, SF Compact, SF Mono and New York files into `/usr/share/fonts`.
The family names come from Apple's SF Pro files and are `SF Pro Display`, `SF Pro Text`, `SF Pro`
and `SF Pro Rounded`; check yours with `fc-list | grep "SF Pro"`. I have not run the package.

Fonts you already saved in `~/.config/noctil/userconfig.json` (`textFontFamily`, `heroFontFamily`,
`timeFontFamily`, `iconFontFamily`) are kept as they are. The new defaults only apply where no value
is set. You can change any of them on the settings app's Fonts page.

## Binds do nothing

Binds only work while the shell is running, and the installer script does not start it (it passes
`--no-service`). Start it first, then check from a terminal:

```bash
noctil                                              # run in the foreground; QML errors print here
quickshell list --all                               # the running instance should be listed
/usr/bin/quickshell ipc --any-display -p /usr/share/noctil show          # lists every target and function
/usr/bin/quickshell ipc --any-display -p /usr/share/noctil call noctil toggleControlCenter
```

If the shell exits straight away, the error printed by `noctil` is the cause. If `show` lists the
targets and the `call` works but the key does nothing, the problem is in the bind. Target names are
`noctil` (all panel functions), `overview`, `island`, `clipboard`, `weather`, `calendar`, `capture`
and `recorder`; function names are listed by `show`.

## Updating

```bash
cd noctilucent
git pull
bash install-tide-island-black.sh
```

The build step is the one that matters; answer no to the steps you already set up.

If you run the shell as a service, restart it so the new build is the one running:

```bash
systemctl --user restart noctil.service
```

Without the service, stop the running shell and start it again (`pkill noctil && noctil`).

## Uninstall

```bash
bash install-tide-island-black.sh --uninstall
```

or `sudo ./install.sh --uninstall` from the checkout. Installed files in `/usr` are removed. Your
`~/.config/noctil` directory, and the matugen template block
are left in place, as is any autostart line you added to your Hyprland config; delete them yourself
if you want them gone.

## Upstream documentation

Features, configuration options, keybinds, IPC commands and the FAQ are upstream's and are not
duplicated here:

- Upstream README: https://github.com/enhaoswen/Tide-island
- Upstream issues: https://github.com/enhaoswen/Tide-island/issues

Upstream is no longer actively maintained and has a rewrite in progress at
[Tide-Island-New](https://github.com/enhaoswen/Tide-Island-New). That rewrite is a different codebase
(not Quickshell); this fork is based on the Quickshell version.

## Credits and license

- **Tide Island** by [enhaoswen](https://github.com/enhaoswen) and its contributors: the design,
  the QML, the C++ backends, the docs and the installer this fork builds on.
- **This fork's changes**: colour tokens, panel surface, palette loading, matugen template, installer
  script, settings app rework, optional extras and README, 2026-11-28.
- **License**: GNU General Public License v3.0, the same as upstream. The original `LICENSE` file is
  unchanged. Source is available in this repository, which is what the license requires.

If you want the original look, use [upstream](https://github.com/enhaoswen/Tide-island).
