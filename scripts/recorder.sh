#!/usr/bin/env bash
# Noctilucent screen recorder helper. Drives gpu-screen-recorder as a detached
# process so a recording survives a shell restart.
#
#   recorder.sh start OUTFILE TARGET [gpu-screen-recorder args...]
#   recorder.sh stop | pause | status
#   recorder.sh list DIR [COUNT]
#
# TARGET is passed to -w (screen, a monitor name, portal, focused) or "region",
# in which case slurp picks the area. "audio" records audio only (no -w).
# Signals follow the gpu-screen-recorder man page: SIGINT stops and saves,
# SIGUSR2 pauses and resumes.

STATE="${XDG_RUNTIME_DIR:-/tmp}/noctil-recorder.state"

read_state() {
    PID=""; STARTED=""; OUT=""
    [ -f "$STATE" ] || return 1
    { read -r PID; read -r STARTED; read -r OUT; } < "$STATE"
    [ -n "$PID" ] && kill -0 "$PID" 2>/dev/null
}

case "${1:-status}" in
    start)
        command -v gpu-screen-recorder >/dev/null 2>&1 || { echo "gpu-screen-recorder not found" >&2; exit 127; }
        if read_state; then echo "already recording" >&2; exit 2; fi
        out="$2"; target="$3"; shift 3 || exit 64
        mkdir -p "$(dirname "$out")" || exit 1
        case "$target" in
            region)
                command -v slurp >/dev/null 2>&1 || { echo "slurp not found" >&2; exit 127; }
                geometry="$(slurp -f '%wx%h+%x+%y')" || exit 3
                [ -n "$geometry" ] || exit 3
                set -- -w region -region "$geometry" "$@"
                ;;
            audio) ;;
            *) set -- -w "$target" "$@" ;;
        esac
        launch() {
            # Job control gives the recorder its own process group and default signal
            # handling; a plain background job in a script ignores SIGINT.
            set -m
            setsid nohup gpu-screen-recorder "$@" -o "$out" >/dev/null 2>"${STATE}.log" &
            pid=$!
            set +m
            sleep 0.6
            kill -0 "$pid" 2>/dev/null
        }
        if ! launch "$@"; then
            # Older versions do not accept "-w screen": retry with the first monitor name.
            mon=""
            if [ "$target" = "screen" ]; then
                mon="$(gpu-screen-recorder --list-monitors 2>/dev/null | head -n 1 | cut -d'|' -f1 | awk '{print $1}')"
            fi
            if [ -n "$mon" ]; then
                retry=()
                prev=""
                for a in "$@"; do
                    if [ "$prev" = "-w" ] && [ "$a" = "screen" ]; then retry+=("$mon"); else retry+=("$a"); fi
                    prev="$a"
                done
                launch "${retry[@]}" || { tail -n 3 "${STATE}.log" >&2; exit 1; }
            else
                tail -n 3 "${STATE}.log" >&2
                exit 1
            fi
        fi
        printf '%s\n%s\n%s\n' "$pid" "$(date +%s)" "$out" > "$STATE"
        echo "started $out"
        ;;
    stop)
        if ! read_state; then rm -f "$STATE"; echo "idle"; exit 0; fi
        kill -INT "$PID"
        for _ in $(seq 1 50); do
            kill -0 "$PID" 2>/dev/null || break
            sleep 0.1
        done
        rm -f "$STATE"
        echo "saved $OUT"
        ;;
    pause)
        read_state || { echo "idle"; exit 0; }
        kill -USR2 "$PID"
        echo "toggled"
        ;;
    status)
        if read_state; then
            echo "recording $STARTED $OUT"
        else
            rm -f "$STATE"
            echo "idle"
        fi
        ;;
    list)
        dir="$2"; count="${3:-8}"
        [ -d "$dir" ] || exit 0
        find "$dir" -maxdepth 1 -type f \( -name '*.mp4' -o -name '*.mkv' -o -name '*.webm' -o -name '*.flv' -o -name '*.mp3' -o -name '*.opus' -o -name '*.flac' \) \
            -printf '%T@\t%s\t%p\n' | sort -rn | head -n "$count"
        ;;
    *)
        echo "usage: recorder.sh start|stop|pause|status|list" >&2
        exit 64
        ;;
esac
