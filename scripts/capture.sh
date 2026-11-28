#!/usr/bin/env bash
# Noctilucent screenshot and color picker helper.
#
#   capture.sh shot region|screen|window OUTFILE png|jpeg COPY(1|0)
#   capture.sh pick            prints the picked color as #RRGGBB
#
# Needs grim and slurp (region), hyprctl and jq (window), wl-copy (copy),
# hyprpicker (pick). Exit codes: 127 missing tool, 3 cancelled.

need() { command -v "$1" >/dev/null 2>&1 || { echo "$1 not found" >&2; exit 127; }; }

case "${1:-}" in
    shot)
        mode="$2"; out="$3"; fmt="${4:-png}"; copy="${5:-1}"
        need grim
        mkdir -p "$(dirname "$out")" || exit 1
        region=()
        case "$mode" in
            region)
                need slurp
                geometry="$(slurp)" || exit 3
                [ -n "$geometry" ] || exit 3
                region=(-g "$geometry")
                ;;
            window)
                need hyprctl; need jq
                geometry="$(hyprctl activewindow -j | jq -r 'if .address then "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])" else empty end')"
                [ -n "$geometry" ] || { echo "no active window" >&2; exit 3; }
                region=(-g "$geometry")
                ;;
            screen) ;;
            *) echo "unknown mode" >&2; exit 64 ;;
        esac
        grim -t "$fmt" "${region[@]}" "$out" || exit 1
        if [ "$copy" = "1" ] && command -v wl-copy >/dev/null 2>&1; then
            mime="image/png"; [ "$fmt" = "jpeg" ] && mime="image/jpeg"
            wl-copy --type "$mime" < "$out"
        fi
        echo "$out"
        ;;
    pick)
        need hyprpicker
        color="$(hyprpicker -n -f hex)" || exit 3
        color="$(printf '%s' "$color" | tr -d '[:space:]')"
        case "$color" in
            \#[0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F]|\#[0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F])
                echo "${color:0:7}" ;;
            *) exit 3 ;;
        esac
        ;;
    *)
        echo "usage: capture.sh shot|pick" >&2
        exit 64
        ;;
esac
