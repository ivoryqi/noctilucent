#!/usr/bin/env python3
"""Regenerate the island colour palette from a wallpaper.

The wallpaper picker runs this after awww accepts a new image, and it is safe
to run by hand:

    wallpaper-colors.py ~/wallpapers/forest.png
    wallpaper-colors.py ~/wallpapers/forest.png --no-hellwal
    wallpaper-colors.py ~/wallpapers/forest.png --mode light --palette /tmp/p.json
    wallpaper-colors.py ~/wallpapers/forest.png --source-color-index 0

Steps, in order:

1. ``hellwal -i <image>``, for anything that reads hellwal templates. It runs
   first so nothing it writes can land after the island palette.
2. ``matugen image <image> -m <mode> --source-color-index <n> --json hex``.
   matugen also renders the templates configured in ~/.config/matugen/config.toml,
   so the terminal side updates in the same run. ``--source-color-index`` is what
   keeps the run non-interactive: without it matugen asks on the terminal which
   source colour to use, and a run started from the island has no terminal to
   answer, so it would fail silently.
3. The scheme matugen prints is mapped onto the island tokens in TOKENS below
   and written to ~/.config/noctil/palette.json (or --palette). This is the last
   thing written, so the island always ends up on matugen's colours. A running
   shell watches that file and reloads itself.

TOKENS mirrors matugen/tide-island.json, which does the same mapping inside
matugen for anyone who wires that template into their matugen config instead.
Keep the two in step.

A missing tool is reported on stderr and skipped, and the other step still
runs. Exit status: 0 when the palette was written (or matugen was off), 1 when
it could not be written, 2 on bad usage.
"""

import argparse
import json
import os
import shutil
import subprocess
import sys
import tempfile

# token, matugen role, alpha prefix, lightness lift in percent
# (lift mixes towards white, a negative value mixes towards black)
TOKENS = [
    ("panel", "surface", None, 0),
    ("surfaceBorder", "on_surface", "14", 0),
    ("surfaceHighlight", "on_surface", "0a", 0),
    ("module", "surface", None, 3),
    ("moduleHover", "surface", None, 7),
    ("track", "surface", None, 2),
    ("cardFillActive", "surface", None, 9),
    ("cardFillHover", "surface", None, 5),
    ("connectivityCard", "surface", None, 4),
    ("connectivityCardHover", "surface", None, 8),
    ("prompt", "surface", None, 2),
    ("input", "surface", None, 0),
    ("inputBorder", "outline_variant", None, 0),
    ("secondaryButton", "outline_variant", None, 4),
    ("textPrimary", "on_surface", None, 0),
    ("textPrimaryBright", "on_surface", None, 6),
    ("textSecondary", "on_surface_variant", None, 0),
    ("textMuted", "on_surface_variant", None, -8),
    ("textSoft", "on_surface_variant", None, -10),
    ("textTertiary", "on_surface_variant", None, -22),
    ("textDisabled", "on_surface_variant", None, -30),
    ("textSubtle", "on_surface_variant", None, -16),
    ("textDim", "on_surface_variant", None, -4),
    ("accent", "primary", None, 0),
    ("accentPressed", "primary_container", None, 0),
    ("accentSoft", "primary", None, 12),
    ("danger", "error", None, 0),
    ("error", "error", None, 0),
    ("disabledControl", "outline", None, 0),
    ("switchOff", "outline_variant", None, 0),
    ("buttonFill", "on_surface", None, 0),
    ("buttonFillHover", "on_surface", None, 6),
    ("buttonFillPressed", "outline", None, 20),
    ("overviewCard", "surface", "ee", 0),
    ("overviewBorder", "on_surface", "24", 0),
    ("overviewInnerBorder", "on_surface", "0a", 0),
    ("workspaceCell", "surface", None, 3),
    ("workspaceCellHover", "surface", None, 7),
    ("workspaceCellBorder", "on_surface", "1a", 0),
    ("workspaceCellBorderHover", "on_surface", "66", 0),
    ("workspaceOverlay", "surface", "42", 0),
    ("workspaceOverlayHover", "surface", "28", 0),
    ("workspaceActiveBorder", "primary", "73", 0),
]


def default_palette_path():
    configured = os.environ.get("TIDE_ISLAND_PALETTE")
    if configured:
        return os.path.expanduser(configured)
    base = os.environ.get("XDG_CONFIG_HOME") or os.path.expanduser("~/.config")
    return os.path.join(base, "noctil", "palette.json")


def parse_color(value):
    """'#rrggbb' or '#aarrggbb' to (r, g, b) ints, or None."""
    if not isinstance(value, str):
        return None
    text = value.strip().lstrip("#")
    if len(text) == 8:
        text = text[2:]
    if len(text) != 6:
        return None
    try:
        return tuple(int(text[i:i + 2], 16) for i in (0, 2, 4))
    except ValueError:
        return None


def lift(rgb, percent):
    if not percent:
        return rgb
    target = 255.0 if percent > 0 else 0.0
    amount = min(abs(percent), 100.0) / 100.0
    return tuple(int(round(channel + (target - channel) * amount)) for channel in rgb)


def to_hex(rgb, alpha=None):
    body = "".join("%02x" % channel for channel in rgb)
    return "#" + (alpha or "") + body


def scheme_from_json(data, mode):
    """Pull the role map for one mode out of whatever matugen printed.

    Handles the 4.x shape {"colors": {"dark": {...}}}, the older
    {"dark": {...}}, a flat role map, and roles given as {"color": "#..."}.
    """
    containers = []
    if isinstance(data, dict) and isinstance(data.get("colors"), dict):
        containers.append(data["colors"])
    if isinstance(data, dict):
        containers.append(data)
        for value in data.values():
            if isinstance(value, dict) and "surface" in value:
                containers.append(value)

    for container in containers:
        candidate = container.get(mode) if isinstance(container, dict) else None
        if isinstance(candidate, dict) and "surface" in candidate:
            return candidate
    for container in containers:
        if isinstance(container, dict) and "surface" in container and isinstance(container.get("surface"), (str, dict)):
            return container
    return {}


def role_value(roles, name):
    value = roles.get(name)
    if isinstance(value, dict):
        value = value.get("color")
    return parse_color(value)


def run_matugen(image, mode, source_color_index, quiet):
    executable = shutil.which("matugen")
    if not executable:
        print("matugen: not found in PATH, skipping the matugen step", file=sys.stderr)
        return None

    # matugen takes 0 to 3 here (0 is the most dominant colour in the image, 1
    # the second). Passing it at all is what skips the interactive source-colour
    # prompt; a value outside the range makes matugen exit instead.
    index = max(0, min(3, int(source_color_index)))
    if index != int(source_color_index):
        print("matugen: source colour index %s is outside 0-3, using %d" % (source_color_index, index), file=sys.stderr)

    command = [executable, "image", image, "-m", mode,
               "--source-color-index", str(index), "--json", "hex"]
    result = subprocess.run(command, capture_output=True, text=True)
    if result.returncode != 0:
        detail = (result.stderr or result.stdout or "").strip().splitlines()
        print("matugen: exited %d%s" % (result.returncode, (": " + detail[-1]) if detail else ""), file=sys.stderr)
        return None

    stdout = result.stdout or ""
    start = stdout.find("{")
    if start < 0:
        print("matugen: printed no JSON palette", file=sys.stderr)
        return None
    try:
        data = json.loads(stdout[start:])
    except ValueError:
        try:
            data, _ = json.JSONDecoder().raw_decode(stdout[start:])
        except ValueError:
            print("matugen: could not parse the JSON palette", file=sys.stderr)
            return None

    roles = scheme_from_json(data, mode)
    if not roles:
        print("matugen: no '%s' roles in its JSON palette" % mode, file=sys.stderr)
        return None
    return roles


def write_palette(path, roles):
    palette = {}
    for token, role, alpha, percent in TOKENS:
        rgb = role_value(roles, role)
        if rgb is None:
            continue
        palette[token] = to_hex(lift(rgb, percent), alpha)
    if not palette:
        return 0

    directory = os.path.dirname(os.path.abspath(path))
    os.makedirs(directory, exist_ok=True)
    handle, temporary = tempfile.mkstemp(dir=directory, prefix=".palette-", suffix=".json")
    try:
        with os.fdopen(handle, "w", encoding="utf-8") as stream:
            json.dump(palette, stream, indent=2, sort_keys=True)
            stream.write("\n")
        os.replace(temporary, path)
    except Exception:
        try:
            os.unlink(temporary)
        except OSError:
            pass
        raise
    return len(palette)


def run_hellwal(image, mode):
    executable = shutil.which("hellwal")
    if not executable:
        print("hellwal: not found in PATH, skipping the hellwal step", file=sys.stderr)
        return False

    command = [executable, "-i", image]
    if mode == "light":
        command.append("--light")
    result = subprocess.run(command, capture_output=True, text=True)
    if result.returncode != 0:
        detail = (result.stderr or result.stdout or "").strip().splitlines()
        print("hellwal: exited %d%s" % (result.returncode, (": " + detail[-1]) if detail else ""), file=sys.stderr)
        return False
    return True


def main():
    parser = argparse.ArgumentParser(description="Regenerate the island palette from a wallpaper.")
    parser.add_argument("image", help="wallpaper image")
    parser.add_argument("--matugen", action="store_true", default=True, help="run matugen (default)")
    parser.add_argument("--no-matugen", dest="matugen", action="store_false", help="skip matugen")
    parser.add_argument("--hellwal", action="store_true", default=True, help="run hellwal (default)")
    parser.add_argument("--no-hellwal", dest="hellwal", action="store_false", help="skip hellwal")
    parser.add_argument("--mode", choices=["dark", "light"], default="dark", help="colour mode (default dark)")
    parser.add_argument("--source-color-index", type=int, default=1,
                        help="colour matugen takes from the image: 0 most dominant, 1 second, up to 3 (default 1); passing it also skips matugen's interactive prompt")
    parser.add_argument("--palette", default=default_palette_path(), help="palette file to write")
    parser.add_argument("--quiet", action="store_true", help="print nothing on success")
    arguments = parser.parse_args()

    image = os.path.expanduser(arguments.image)
    if not os.path.isfile(image):
        print("no such image: %s" % image, file=sys.stderr)
        return 2

    status = 0

    # hellwal first, matugen last: the palette matugen produces is what the
    # island reads, so it is the last thing written. Each step stands alone,
    # so a missing or failing hellwal never stops matugen from running.
    if arguments.hellwal:
        run_hellwal(image, arguments.mode)

    if arguments.matugen:
        roles = run_matugen(image, arguments.mode, arguments.source_color_index, arguments.quiet)
        if roles is None:
            status = 1
        else:
            try:
                written = write_palette(arguments.palette, roles)
            except OSError as error:
                print("palette: could not write %s: %s" % (arguments.palette, error), file=sys.stderr)
                status = 1
            else:
                if written == 0:
                    print("palette: matugen had no usable roles, %s left alone" % arguments.palette, file=sys.stderr)
                    status = 1
                elif not arguments.quiet:
                    print("palette: %d tokens written to %s" % (written, arguments.palette))

    return status


if __name__ == "__main__":
    sys.exit(main())
