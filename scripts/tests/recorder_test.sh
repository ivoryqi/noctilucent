#!/usr/bin/env bash
# Runs scripts/recorder.sh against a stub gpu-screen-recorder (no GPU needed).
set -u
here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"; trap 'kill $(cat "$tmp/run/noctil-recorder.state.pid" 2>/dev/null) 2>/dev/null; rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/run"
cat > "$tmp/bin/gpu-screen-recorder" <<'S'
#!/usr/bin/env bash
out=""; while [ $# -gt 0 ]; do [ "$1" = "-o" ] && out="$2"; shift; done
[ -n "${STUB_FAIL:-}" ] && { echo "stub: invalid argument" >&2; exit 1; }
trap 'echo data > "$out"; exit 0' INT
trap 'touch "$(dirname "$out")/paused"' USR2
while true; do sleep 0.1; done
S
chmod +x "$tmp/bin/gpu-screen-recorder"
export PATH="$tmp/bin:$PATH" XDG_RUNTIME_DIR="$tmp/run"
R="$here/../recorder.sh"; fail=0
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1 (got '$2', want '$3')"; fail=1; fi; }
out="$tmp/v/a.mp4"
bash "$R" start "$out" screen >/dev/null; check "start" "$?" "0"
check "status" "$(bash "$R" status | cut -d' ' -f1)" "recording"
bash "$R" start "$out" screen >/dev/null 2>&1; check "double start refused" "$?" "2"
bash "$R" pause >/dev/null; sleep 0.3; check "pause" "$([ -e "$tmp/v/paused" ] && echo y)" "y"
bash "$R" stop >/dev/null; check "stop saves" "$?" "0"
check "file written" "$([ -s "$out" ] && echo y)" "y"
check "idle after stop" "$(bash "$R" status)" "idle"
STUB_FAIL=1 bash "$R" start "$tmp/v/b.mp4" screen >/dev/null 2>&1; check "failed start" "$?" "1"
check "idle after failed start" "$(bash "$R" status)" "idle"
exit $fail
