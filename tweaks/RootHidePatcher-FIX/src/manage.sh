#!/bin/bash
set -euo pipefail
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
DATA="${RH_FIX_DATA:-/usr/libexec/roothidepatcherfix}"
STATE="${RH_FIX_STATE:-/var/lib/roothidepatcherfix}"
APP="${RH_FIX_APP:-/Applications/Patcher.app}"
HELPER_LINK="${RH_FIX_HELPER_LINK:-../../usr/libexec/roothidepatcherfix/rpath_dedup.awk}"
. "$DATA/manifest"
hash() { sha256sum "$1" | cut -d ' ' -f1; }
message() { printf 'RootHidePatcher FIX: %s\n' "$*"; }
is_known_previous() {
    local h="$1"
    [ -n "$h" ] || return 1
    if [ -n "${PREV_SHA256:-}" ] && [ "$h" = "$PREV_SHA256" ]; then
        return 0
    fi
    local previous
    previous=$(cat "$STATE/installed.sha256" 2>/dev/null || true)
    [ -n "$previous" ] && [ "$h" = "$previous" ]
}
case "${1:-}" in
apply)
    if [ ! -f "$APP/patch.sh" ]; then
        message 'Patcher is not installed; no files changed.'
        exit 0
    fi
    current=$(hash "$APP/patch.sh")
    if [ "$current" != "$BASE_SHA256" ] && [ "$current" != "$FIXED_SHA256" ]; then
        if ! is_known_previous "$current" || [ ! -f "$STATE/patch.sh.original" ] || [ "$(hash "$STATE/patch.sh.original")" != "$BASE_SHA256" ]; then
            message 'Unrecognized patch.sh; preserved without changes.'
            if [ "${2:-}" = triggered ]; then
                mkdir -p "$STATE"
                printf 'unsupported\n' > "$STATE/status"
                exit 0
            fi
            exit 1
        fi
    fi
    if [ -e "$APP/rpath_dedup.awk" ] || [ -L "$APP/rpath_dedup.awk" ]; then
        if [ ! -L "$APP/rpath_dedup.awk" ] || [ "$(readlink "$APP/rpath_dedup.awk")" != "$HELPER_LINK" ]; then
            message 'An existing helper belongs to another installation; preserved.'
            exit 1
        fi
    fi
    mkdir -p "$STATE"
    chmod 755 "$STATE"
    if [ ! -f "$STATE/patch.sh.original" ]; then
        if [ "$current" != "$BASE_SHA256" ]; then
            message 'Original backup is missing; refusing to replace the script.'
            exit 1
        fi
        cp -p "$APP/patch.sh" "$STATE/patch.sh.original"
    fi
    if [ "$(hash "$STATE/patch.sh.original")" != "$BASE_SHA256" ]; then
        message 'Original backup checksum differs; no files changed.'
        exit 1
    fi
    if [ ! -r "$DATA/patch.sh.opt" ] || [ "$(hash "$DATA/patch.sh.opt")" != "$FIXED_SHA256" ]; then
        message 'Packaged script checksum differs; no files changed.'
        exit 1
    fi
    if [ ! -r "$DATA/rpath_dedup.awk" ] || [ "$(hash "$DATA/rpath_dedup.awk")" != "$HELPER_SHA256" ]; then
        message 'Helper checksum differs; no files changed.'
        exit 1
    fi
    temporary=$(mktemp "$APP/.patch.sh.fix.XXXXXX")
    trap 'rm -f "$temporary"' EXIT
    cp "$DATA/patch.sh.opt" "$temporary"
    /bin/bash -n "$temporary"
    if [ "$(hash "$temporary")" != "$FIXED_SHA256" ]; then
        message 'Generated script checksum differs; no files changed.'
        exit 1
    fi
    chmod 755 "$temporary"
    if [ "$(id -u)" -eq 0 ]; then
        chown root:wheel "$temporary" 2>/dev/null || chown 0:0 "$temporary"
    fi
    if [ ! -L "$APP/rpath_dedup.awk" ]; then
        ln -s "$HELPER_LINK" "$APP/rpath_dedup.awk"
    fi
    mv -f "$temporary" "$APP/patch.sh"
    trap - EXIT
    printf '%s\n' "$FIXED_SHA256" > "$STATE/installed.sha256"
    printf 'active\n' > "$STATE/status"
    message 'Active. Fast converter (exclude_files fix, parallel Mach-O, LC_RPATH dedup) enabled.'
    ;;
restore)
    current=$(hash "$APP/patch.sh" 2>/dev/null || true)
    if [ -n "$current" ] && { [ "$current" = "$FIXED_SHA256" ] || is_known_previous "$current"; }; then
        if [ ! -f "$STATE/patch.sh.original" ] || [ "$(hash "$STATE/patch.sh.original")" != "$BASE_SHA256" ]; then
            message 'Original backup unavailable; removal stopped to preserve the working script.'
            exit 1
        fi
        temporary=$(mktemp "$APP/.patch.sh.restore.XXXXXX")
        trap 'rm -f "$temporary"' EXIT
        cp -p "$STATE/patch.sh.original" "$temporary"
        mv -f "$temporary" "$APP/patch.sh"
        trap - EXIT
        message 'Original patch.sh restored.'
    elif [ -n "$current" ] && [ "$current" != "$BASE_SHA256" ]; then
        message 'Patcher changed since installation; its script was preserved.'
        if grep -q 'dedup_rpaths' "$APP/patch.sh" && [ -L "$APP/rpath_dedup.awk" ] && [ "$(readlink "$APP/rpath_dedup.awk")" = "$HELPER_LINK" ]; then
            temporary=$(mktemp "$APP/.rpath_dedup.saved.XXXXXX")
            cp "$DATA/rpath_dedup.awk" "$temporary"
            chmod 644 "$temporary"
            mv -f "$temporary" "$APP/rpath_dedup.awk"
        fi
    fi
    if [ -L "$APP/rpath_dedup.awk" ] && [ "$(readlink "$APP/rpath_dedup.awk")" = "$HELPER_LINK" ]; then
        rm -f "$APP/rpath_dedup.awk"
    fi
    mkdir -p "$STATE"
    printf 'inactive\n' > "$STATE/status"
    ;;
status)
    if [ -f "$APP/patch.sh" ] && [ "$(hash "$APP/patch.sh")" = "$FIXED_SHA256" ] && [ -f "$APP/rpath_dedup.awk" ] && [ "$(hash "$APP/rpath_dedup.awk")" = "$HELPER_SHA256" ]; then
        message active
    else
        message inactive
        exit 1
    fi
    ;;
*) message 'Usage: manage.sh apply [triggered] | restore | status'; exit 1 ;;
esac
