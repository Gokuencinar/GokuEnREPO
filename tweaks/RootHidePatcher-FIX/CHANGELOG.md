# Changelog

## 2.0.0

- Fix the `exclude_files` globbing bug that leaked `.png` assets into the per-file conversion loop.
- Batch `file -b -f` classification, fuse `sed -i` passes, and run `plutil -convert xml1` only on `LaunchDaemons` and `libSandy` plists.
- Parallelize Mach-O patching (`otool -l`, grouped `install_name_tool`, per-slice `LC_RPATH` deduplication, `ldid`) across active CPU cores.
- Skip rewriting clean Mach-O binaries in `rpath_dedup.awk` when no duplicate `LC_RPATH` entries are present.
- Enable multi-threaded `dpkg-deb -Zzstd` repacking and seamless upgrade from `1.0.x`.

## 1.0.1

Simplified descriptions and documentation.

## 1.0.0

Fix duplicate LC_RPATH entries during conversion.
