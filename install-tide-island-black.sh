#!/usr/bin/env bash
# tide-island-black installer.
#
# Builds and installs this fork of Tide Island (now named Noctilucent), then offers to wire up
# the matugen palette. Every step that changes your system asks
# first; pressing Enter skips that step.
#
# Usage: bash install-tide-island-black.sh [--yes] [--dry-run] [--uninstall]

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR
readonly CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
readonly TIDE_CONFIG_DIR="$CONFIG_DIR/noctil"
readonly LEGACY_CONFIG_DIR="$CONFIG_DIR/tide-island"
readonly PALETTE_FILE="$TIDE_CONFIG_DIR/palette.json"
readonly TEMPLATE_FILE="$TIDE_CONFIG_DIR/matugen-template.json"
readonly MATUGEN_CONFIG="$CONFIG_DIR/matugen/config.toml"
readonly QT_MINIMUM="6.6.0"

ASSUME_YES=0
DRY_RUN=0
UNINSTALL=0
INSTALLED=0

say() {
    printf '%s\n' "$*"
}

step() {
    printf '\n== %s\n' "$*"
}

warn() {
    printf 'warning: %s\n' "$*" >&2
}

die() {
    printf 'error: %s\n' "$*" >&2
    exit 1
}

# Prompts read from fd 3, which is the terminal, never from stdin: under
# `curl ... | bash` stdin is the script itself.
HAVE_TERMINAL=0
if { exec 3</dev/tty; } 2>/dev/null; then
    HAVE_TERMINAL=1
elif [[ -t 0 ]]; then
    exec 3<&0
    HAVE_TERMINAL=1
fi

have_terminal() {
    (( HAVE_TERMINAL ))
}

confirm() {
    local prompt="$1" reply=""

    if (( ASSUME_YES )); then
        printf '  %s -> yes (--yes)\n' "$prompt"
        return 0
    fi

    printf '  %s [y/N] ' "$prompt"
    read -r reply <&3 || reply=""
    case "$reply" in
        [yY] | [yY][eE][sS]) return 0 ;;
        *) return 1 ;;
    esac
}

run() {
    printf '  $'
    printf ' %q' "$@"
    printf '\n'
    if (( DRY_RUN )); then
        return 0
    fi
    "$@"
}

usage() {
    cat <<'USAGE'
tide-island-black installer

  --yes        answer yes to every step instead of asking
  --dry-run    print the commands without running them
  --uninstall  remove the installed files (keeps your config)
  --help       show this message

Without flags it walks through: dependencies, build and install, and matugen,
asking before each step. It does not edit your Hyprland config.
USAGE
}

parse_args() {
    while (($# > 0)); do
        case "$1" in
            --yes | -y) ASSUME_YES=1 ;;
            --dry-run | -n) DRY_RUN=1 ;;
            --uninstall) UNINSTALL=1 ;;
            --help | -h)
                usage
                exit 0
                ;;
            *)
                die "unknown option: $1 (try --help)"
                ;;
        esac
        shift
    done
}

qt_version() {
    local version=""

    if command -v pkg-config >/dev/null 2>&1; then
        version="$(pkg-config --modversion Qt6Core 2>/dev/null || true)"
    fi
    if [[ -z "$version" ]] && command -v qtpaths6 >/dev/null 2>&1; then
        version="$(qtpaths6 --qt-version 2>/dev/null || true)"
    fi
    if [[ -z "$version" ]] && [[ -x /usr/lib/qt6/bin/qtpaths6 ]]; then
        version="$(/usr/lib/qt6/bin/qtpaths6 --qt-version 2>/dev/null || true)"
    fi

    printf '%s' "$version"
}

version_at_least() {
    local current="$1" minimum="$2"

    [[ -n "$current" ]] || return 1
    [[ "$(printf '%s\n%s\n' "$minimum" "$current" | sort -V | head -n1)" == "$minimum" ]]
}

preflight() {
    step "Checking the machine"

    if [[ ! -f "$SCRIPT_DIR/install.sh" || ! -f "$SCRIPT_DIR/CMakeLists.txt" ]]; then
        die "run this from the tide-island-black checkout (install.sh and CMakeLists.txt not found)"
    fi

    if [[ ! -f "$SCRIPT_DIR/matugen/tide-island.json" ]]; then
        warn "matugen/tide-island.json is missing from this checkout; the matugen step will be skipped"
    fi

    if command -v pacman >/dev/null 2>&1; then
        say "  distribution: Arch-based (pacman found)"
    else
        warn "this script only knows Arch's package names; install Qt 6.6+, Quickshell 0.3+ and the build tools yourself"
    fi

    local version
    version="$(qt_version)"
    if [[ -z "$version" ]]; then
        warn "Qt 6 development files not detected yet"
    elif version_at_least "$version" "$QT_MINIMUM"; then
        say "  Qt: $version"
    else
        warn "Qt $version is older than $QT_MINIMUM, which Quickshell needs"
    fi

    if command -v quickshell >/dev/null 2>&1; then
        say "  quickshell: $(command -v quickshell)"
    else
        warn "no quickshell on PATH; install.sh will build its pinned v0.3.0 from source (needs the full Qt/Wayland dev set)"
    fi
}

install_dependencies() {
    step "Dependencies"

    local packages=(
        base-devel git cmake ninja pkgconf
        qt6-base qt6-declarative qt6-websockets qt6-5compat qt6-wayland
        qt6-connectivity qt6-svg
        wireplumber pipewire dbus xdg-utils libpulse
        brightnessctl upower bluez bluez-utils cliphist wl-clipboard
        cava
    )

    say "  packages: ${packages[*]}"
    if ! confirm "Install these with pacman?"; then
        say "  skipped"
        return 0
    fi

    run sudo pacman -S --needed --noconfirm "${packages[@]}"

    if ! command -v quickshell >/dev/null 2>&1; then
        if confirm "No quickshell found. Install it from the AUR with your helper now?"; then
            if command -v yay >/dev/null 2>&1; then
                run yay -S --needed quickshell
            elif command -v paru >/dev/null 2>&1; then
                run paru -S --needed quickshell
            else
                warn "no yay or paru found; install quickshell (>= 0.3.0) from the AUR yourself"
            fi
        fi
    fi
}

build_and_install() {
    step "Build and install"

    say "  this runs the project's own installer: install.sh --skip-deps --force --no-service"
    say "  it builds with CMake and installs into /usr, which needs sudo"
    if ! confirm "Build and install now?"; then
        say "  skipped"
        return 0
    fi

    # install.sh refuses to run as root (it calls sudo itself where needed) and
    # asks its own yes/no question on stdin, which is not a terminal under the
    # curl bootstrap. We already asked above, so pass --yes. A failed build must
    # not stop the script: the matugen step below does not depend on it.
    if run "$SCRIPT_DIR/install.sh" --skip-deps --force --no-service --yes; then
        if (( ! DRY_RUN )); then
            INSTALLED=1
        fi
    else
        warn "build and install failed (see the output above); continuing with the matugen step"
    fi
}

migrate_config() {
    step "Old config"
    if [[ -d "$TIDE_CONFIG_DIR" || ! -d "$LEGACY_CONFIG_DIR" ]]; then
        say "  nothing to migrate"
        return 0
    fi
    say "  found $LEGACY_CONFIG_DIR (palette, favorites, bar style, settings)"
    if ! confirm "Copy it to $TIDE_CONFIG_DIR? The old folder is kept."; then
        say "  skipped (the launcher also copies it on first start if the new folder is missing)"
        return 0
    fi
    if (( ! DRY_RUN )); then
        cp -a -- "$LEGACY_CONFIG_DIR" "$TIDE_CONFIG_DIR"
        local f
        for f in "$TIDE_CONFIG_DIR"/*.conf "$TIDE_CONFIG_DIR"/*.kdl; do
            [[ -f "$f" ]] && sed -i -e 's|/usr/share/tide-island|/usr/share/noctil|g' -e 's| call tide | call noctil |g' "$f"
        done
    fi
    say "  copied. Update your own hyprland binds: -p /usr/share/noctil ... call noctil <function>"
}

wire_matugen() {
    step "Matugen palette"

    if [[ ! -f "$SCRIPT_DIR/matugen/tide-island.json" ]]; then
        warn "matugen/tide-island.json is missing from this checkout; skipping the matugen step"
        return 0
    fi

    say "  the island reads $PALETTE_FILE and reloads it while running"
    if ! confirm "Install the palette template and wire it into matugen?"; then
        say "  skipped"
        return 0
    fi

    if (( ! DRY_RUN )); then
        mkdir -p -- "$TIDE_CONFIG_DIR"
        cp -- "$SCRIPT_DIR/matugen/tide-island.json" "$TEMPLATE_FILE"
    fi
    say "  template: $TEMPLATE_FILE"

    local block
    block="[templates.noctil]
input_path = '$TEMPLATE_FILE'
output_path = '$PALETTE_FILE'"

    if [[ -f "$MATUGEN_CONFIG" ]] && grep -q '^\[templates\.noctil\]' "$MATUGEN_CONFIG"; then
        say "  $MATUGEN_CONFIG already has a noctil template, leaving it alone"
    elif [[ -f "$MATUGEN_CONFIG" ]] && grep -q '^\[templates\.tide-island\]' "$MATUGEN_CONFIG"; then
        say "  $MATUGEN_CONFIG has the old tide-island template; it still writes to the old palette path"
        if confirm "Point it at $CONFIG_DIR/noctil (a backup is made)?"; then
            if (( ! DRY_RUN )); then
                cp -- "$MATUGEN_CONFIG" "$MATUGEN_CONFIG.bak.$(date +%Y%m%d%H%M%S)"
                sed -i -e 's|/tide-island/matugen-template.json|/noctil/matugen-template.json|g' -e 's|/tide-island/palette.json|/noctil/palette.json|g' "$MATUGEN_CONFIG"
            fi
            say "  updated the old block"
        else
            say "  left alone; the palette will not update until you change those two paths"
        fi
    else
        say "  will add to $MATUGEN_CONFIG:"
        printf '%s\n' "$block" | sed 's/^/    /'
        if confirm "Add it?"; then
            if (( ! DRY_RUN )); then
                mkdir -p -- "$(dirname -- "$MATUGEN_CONFIG")"
                if [[ -f "$MATUGEN_CONFIG" ]]; then
                    cp -- "$MATUGEN_CONFIG" "$MATUGEN_CONFIG.bak.$(date +%Y%m%d%H%M%S)"
                fi
                {
                    printf '\n'
                    printf '%s\n' "$block"
                } >>"$MATUGEN_CONFIG"
            fi
            if (( DRY_RUN )); then
                say "  would add it"
            else
                say "  added (backup kept next to the config)"
            fi
        else
            say "  skipped"
        fi
    fi

    if ! command -v matugen >/dev/null 2>&1; then
        warn "matugen is not installed, so no palette can be generated yet"
        if ! command -v pacman >/dev/null 2>&1; then
            say "  install matugen yourself, then run: matugen image <wallpaper>"
            return 0
        fi
        say "  matugen is in the Arch extra repository"
        if confirm "Install matugen with pacman?"; then
            run sudo pacman -S --needed --noconfirm matugen || warn "pacman could not install matugen"
        elif command -v yay >/dev/null 2>&1 && confirm "Install matugen-bin from the AUR with yay instead?"; then
            run yay -S --needed matugen-bin || warn "yay could not install matugen-bin"
        elif command -v paru >/dev/null 2>&1 && confirm "Install matugen-bin from the AUR with paru instead?"; then
            run paru -S --needed matugen-bin || warn "paru could not install matugen-bin"
        fi
        if (( ! DRY_RUN )) && ! command -v matugen >/dev/null 2>&1; then
            say "  matugen still not installed; run later: matugen image <wallpaper> --prefer saturation"
            return 0
        fi
    fi

    say "  generate a palette now? give a wallpaper path, or press Enter to skip"
    local wallpaper=""
    if (( ASSUME_YES )); then
        say "  skipped (--yes does not guess a wallpaper)"
        return 0
    fi
    printf '  wallpaper: '
    read -r wallpaper <&3 || wallpaper=""
    if [[ -z "$wallpaper" ]]; then
        say "  skipped"
        return 0
    fi
    if [[ ! -f "$wallpaper" ]]; then
        warn "no such file: $wallpaper"
        return 0
    fi
    run matugen image "$wallpaper" --prefer saturation
    say "  palette written to $PALETTE_FILE; a running island picks it up on its own"
}

finish() {
    step "Done"
    if (( ! INSTALLED )); then
        say "  nothing was installed in this run (build step skipped or dry run)"
        say "  palette:     $PALETTE_FILE"
        return 0
    fi
    say "  binary:      /usr/bin/noctil"
    say "  settings:    Noctilucent Settings in your launcher (noctil-config-app)"
    say "  palette:     $PALETTE_FILE"
    say "  uninstall:   bash install-tide-island-black.sh --uninstall"
}

uninstall_all() {
    step "Uninstall"
    say "  removes the files install.sh put in /usr; your config and palette stay"
    if ! confirm "Remove Noctilucent from /usr?"; then
        say "  skipped"
        return 0
    fi
    run "$SCRIPT_DIR/install.sh" --uninstall --yes || warn "uninstall reported an error (see above)"
    say "  left in place: $TIDE_CONFIG_DIR, the matugen template block"
}

main() {
    parse_args "$@"

    if (( UNINSTALL )); then
        uninstall_all
        return 0
    fi

    if (( ! ASSUME_YES )) && ! have_terminal; then
        die "no terminal to ask questions on; rerun with --yes for a non-interactive install"
    fi

    preflight
    install_dependencies
    build_and_install
    migrate_config
    wire_matugen
    finish
}

main "$@"
