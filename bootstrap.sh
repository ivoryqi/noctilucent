#!/usr/bin/env bash
# Bootstrap for Noctilucent (repo: noctilucent, formerly tide-island-black).
#
#   curl -fsSL https://raw.githubusercontent.com/ivoryqi/noctilucent/main/bootstrap.sh | bash
#
# Downloads the repository into a temporary directory and runs its installer
# there. Arguments are passed through, so this works too:
#
#   curl -fsSL .../bootstrap.sh | bash -s -- --dry-run
#
# The installer asks before every step that changes the system.

set -euo pipefail

readonly REPO_SLUG="ivoryqi/noctilucent"
readonly BRANCH="main"
readonly ARCHIVE_URL="https://github.com/${REPO_SLUG}/archive/refs/heads/${BRANCH}.tar.gz"
readonly INSTALLER="install-tide-island-black.sh"

say() {
    printf '%s\n' "$*"
}

die() {
    printf 'error: %s\n' "$*" >&2
    exit 1
}

# Piped into bash, stdin is the script itself, so the installer cannot ask
# anything. It reads prompts from /dev/tty; if there is no terminal at all,
# stop here rather than running a half-interactive install.
if [[ ! -t 0 ]] && ! ( : </dev/tty ) 2>/dev/null; then
    case " $* " in
        *" --yes "* | *" -y "*) ;;
        *)
            die "no terminal for the installer's questions; rerun with --yes, or download the repo and run the script directly"
            ;;
    esac
fi

tmp_dir="$(mktemp -d)"
cleanup() {
    rm -rf -- "$tmp_dir"
}
trap cleanup EXIT

say "Downloading ${REPO_SLUG} (${BRANCH})"
if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$ARCHIVE_URL" -o "$tmp_dir/repo.tar.gz"
elif command -v wget >/dev/null 2>&1; then
    wget -qO "$tmp_dir/repo.tar.gz" "$ARCHIVE_URL"
else
    die "need curl or wget to download the repository"
fi

tar -xzf "$tmp_dir/repo.tar.gz" -C "$tmp_dir"
src_dir="$tmp_dir/${REPO_SLUG##*/}-${BRANCH}"
[[ -f "$src_dir/$INSTALLER" ]] || die "unexpected archive layout: $INSTALLER not found"

say "Running the installer from $src_dir"
bash "$src_dir/$INSTALLER" "$@"
