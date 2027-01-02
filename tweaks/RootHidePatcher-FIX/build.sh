#!/bin/bash
set -euo pipefail
umask 022
cd "$(dirname "$0")"

sha() { sha256sum "$1" | cut -d ' ' -f1; }

# Verify manifest matches packaged files before building
. src/manifest
actual_fixed=$(sha src/patch.sh.opt)
actual_helper=$(sha src/rpath_dedup.awk)
if [ "$actual_fixed" != "$FIXED_SHA256" ]; then
    echo "manifest FIXED_SHA256 mismatch: expected $FIXED_SHA256 got $actual_fixed" >&2
    exit 1
fi
if [ "$actual_helper" != "$HELPER_SHA256" ]; then
    echo "manifest HELPER_SHA256 mismatch: expected $HELPER_SHA256 got $actual_helper" >&2
    exit 1
fi

stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
chmod 0755 "$stage"
mkdir -p "$stage/DEBIAN" "$stage/usr/libexec/roothidepatcherfix" debs
install -m 644 src/control src/triggers "$stage/DEBIAN/"
install -m 755 src/postinst src/prerm "$stage/DEBIAN/"
install -m 755 src/manage.sh "$stage/usr/libexec/roothidepatcherfix/"
install -m 755 src/patch.sh.opt "$stage/usr/libexec/roothidepatcherfix/"
install -m 644 src/rpath_dedup.awk src/manifest "$stage/usr/libexec/roothidepatcherfix/"

# Generate DEBIAN/md5sums
(cd "$stage" && md5sum usr/libexec/roothidepatcherfix/* > DEBIAN/md5sums)
chmod 644 "$stage/DEBIAN/md5sums"

for script in src/manage.sh src/postinst src/prerm src/patch.sh.opt; do
    bash -n "$script"
done

dpkg-deb --root-owner-group -Zxz -b "$stage" debs/com.gokuencinar.roothidepatcherfix_2.0.0_iphoneos-arm64e.deb
