#!/usr/bin/env bash
set -euo pipefail

: > Packages
for package_dir in tweaks/*/debs; do
  [ -d "$package_dir" ] || continue
  dpkg-scanpackages -m "$package_dir" /dev/null >> Packages
done

python3 - <<'PY'
from pathlib import Path
import sys
from scripts.bandlock_publication import publishable

path = Path("Packages")
raw = path.read_text().strip()
blocks = [] if not raw else raw.split("\n\n")
out = []

split_names = {
    "com.betterwifirh.tweak.roothide": (
        "BetterWiFi RH (RootHide)",
        "Advanced Wi-Fi tools with connected-network details, quality score, live signal history, diagnostics, and improved 2.4/5/6 GHz filtering.",
    ),
    "com.betterwifirh.tweak.dopamine": (
        "BetterWiFi RH (Dopamine)",
        "Advanced Wi-Fi tools with connected-network details, quality score, live signal history, diagnostics, and improved 2.4/5/6 GHz filtering.",
    ),
    "com.betterwifirh.tweak.rootful": (
        "BetterWiFi RH (Rootful)",
        "Advanced Wi-Fi tools with connected-network details, quality score, live signal history, diagnostics, and improved 2.4/5/6 GHz filtering.",
    ),
}

for block in blocks:
    lines = block.splitlines()
    fields = {}
    for line in lines:
        if ": " in line:
            k, v = line.split(": ", 1)
            fields[k] = v

    package = fields.get("Package")

    # The release channel is an explicit allow-list. Never allow local or
    # CI experiment versions (rhscan, rhui, diagnostics, etc.) into Sileo,
    # even if their DEB was accidentally copied into tweaks/BandLock/debs.
    if not publishable(package or "", fields.get("Version", "")):
        print(f"Skipping unpublished BandLock package: {package} "
              f"{fields.get('Version', '<missing>')}", file=sys.stderr)
        continue

    if package in {
        "com.gokuencinar.bandlock",
        "com.gokuencinar.bandlock.dopamine",
        "com.gokuencinar.bandlock.rootful",
    }:
        description = (
            "Control cellular network modes and LTE/5G bands, monitor live signal data "
            "with the Analyzer, check country band compatibility, and access quick "
            "network controls from Control Center."
        )
        block = "\n".join(
            f"Description: {description}" if line.startswith("Description: ") else line
            for line in block.splitlines()
        )

    if package == "com.gokuencinar.nukewireless":
        variant = {"iphoneos-arm64":"Dopamine", "iphoneos-arm64e":"RootHide", "iphoneos-arm":"Rootful"}[fields["Architecture"]]
        rewritten = [line for line in block.splitlines()
                     if not line.startswith(("Name: ", "Description: ", "Depiction: ", "SileoDepiction: ", "Homepage: ", "Icon: "))]
        rewritten.extend([
            f"Name: NukeWireless ({variant})",
            "Description: Block Wi-Fi and personal hotspot devices, scan BLE devices and send Bluetooth advertisements.",
            "Depiction: https://gokuencinar.github.io/GokuEnREPO/tweaks/NukeWireless/depiction.html",
            "SileoDepiction: https://gokuencinar.github.io/GokuEnREPO/tweaks/NukeWireless/depiction.json",
            "Homepage: https://gokuencinar.github.io/GokuEnREPO/tweaks/NukeWireless/depiction.html",
            "Icon: https://raw.githubusercontent.com/Gokuencinar/GokuEnREPO/main/tweaks/NukeWireless/assets/icon.png",
        ])
        block = "\n".join(rewritten)

    # Keep older direct downloads working but expose only the latest release
    # in the package-manager index.
    if package == "com.gokuencinar.appfirewall.poc" and fields.get("Version") != "1.0.1":
        continue

    if package == "com.gokuencinar.appfirewall.poc":
        variants = {
            "iphoneos-arm64": "Dopamine / Rootless",
            "iphoneos-arm64e": "RootHide",
            "iphoneos-arm": "Rootful",
        }
        variant = variants.get(fields.get("Architecture"))
        if variant is None or fields.get("Version") != "1.0.1":
            raise SystemExit(f"Unsupported public AppFirewall package: {fields}")
        rewritten = [line for line in block.splitlines()
                     if not line.startswith(("Name: ", "Description: ", "Depiction: ",
                                             "SileoDepiction: ", "Homepage: ", "Icon: "))]
        rewritten.extend([
            f"Name: AppFirewall ({variant})",
            "Description: Control Wi-Fi and cellular data access for each app individually without having to turn off your device's connection. Compatible with iOS 15 through iOS 18. Other versions later than iOS 18 may not function correctly.",
            "Depiction: https://gokuencinar.github.io/GokuEnREPO/tweaks/AppFirewall/depiction.html",
            "SileoDepiction: https://gokuencinar.github.io/GokuEnREPO/tweaks/AppFirewall/depiction.json",
            "Homepage: https://gokuencinar.github.io/GokuEnREPO/tweaks/AppFirewall/depiction.html",
            "Icon: https://raw.githubusercontent.com/Gokuencinar/GokuEnREPO/main/tweaks/AppFirewall/assets/icon-wifi-corrected.png",
        ])
        block = "\n".join(rewritten)

    if package == "com.betterwifirh.tweak":
        continue

    if package in split_names:
        name, description = split_names[package]
        rewritten = []
        seen = set()
        for line in lines:
            if ": " not in line:
                rewritten.append(line)
                continue
            key, _ = line.split(": ", 1)
            if key == "Name":
                line = f"Name: {name}"
            elif key == "Description":
                line = f"Description: {description}"
            rewritten.append(line)
            seen.add(key)
        if "Homepage" not in seen:
            rewritten.append("Homepage: https://github.com/Gokuencinar/GokuEnREPO/tree/main/tweaks/BetterWiFi-RH")
        if "Depiction" not in seen:
            rewritten.append("Depiction: https://gokuencinar.github.io/GokuEnREPO/tweaks/BetterWiFi-RH/depiction.html")
        block = "\n".join(rewritten)

    if package == "com.ps.cconandoff":
        rewritten = []
        for line in block.splitlines():
            if line.startswith("Description: "):
                line = "Description: Toggle Wi-Fi and Bluetooth On/Off from Control Center (iOS 11+, including iOS 18)."
            elif line.startswith("Depiction: "):
                line = "Depiction: https://gokuencinar.github.io/GokuEnREPO/tweaks/CC-On-Off/depiction.html"
            rewritten.append(line)
        block = "\n".join(rewritten)

    if package == "com.gokuencinar.bettersettings":
        rewritten = [line for line in block.splitlines()
                     if not line.startswith(("Icon: ", "Depiction: ", "Description: "))]
        rewritten.append("Description: A convenient way to organize your tweaks, just like Shuffle did on earlier versions of iOS.")
        rewritten.append("Icon: https://raw.githubusercontent.com/Gokuencinar/GokuEnREPO/main/tweaks/BetterSettings/assets/icon.png")
        rewritten.append("Depiction: https://gokuencinar.github.io/GokuEnREPO/tweaks/BetterSettings/depiction.html")
        if fields.get("Version") == "1.0.3":
            rewritten.append("SileoDepiction: https://gokuencinar.github.io/GokuEnREPO/tweaks/BetterSettings/depiction.json")
        if fields.get("Architecture") == "iphoneos-arm64e":
            rewritten = ["Name: Better Settings (RootHide)" if line.startswith("Name:") else line for line in rewritten]
        block = "\n".join(rewritten)

    if package == "preferenceloader":
        rewritten = [line for line in block.splitlines() if not line.startswith("Description:")]
        if fields.get("Version") == "2.3.3+zbetter4":
            rewritten = [line for line in rewritten if not line.startswith(("Depiction: ", "SileoDepiction: "))]
            rewritten.extend([
                "Depiction: https://gokuencinar.github.io/GokuEnREPO/tweaks/BetterSettings/PreferenceLoader/depiction.html",
                "SileoDepiction: https://gokuencinar.github.io/GokuEnREPO/tweaks/BetterSettings/PreferenceLoader/depiction.json",
            ])
        if fields.get("Architecture") == "iphoneos-arm64e":
            rewritten = ["Name: PreferenceLoader (RootHide)" if line.startswith("Name:") else line for line in rewritten]
        block = "\n".join(rewritten)

    if package == "com.gokuencinar.neara":
        variants = {
            "iphoneos-arm64": "Dopamine / Rootless",
            "iphoneos-arm64e": "RootHide",
        }
        variant = variants.get(fields.get("Architecture"))
        if variant is not None:
            rewritten = [
                line
                for line in block.splitlines()
                if not line.startswith((
                    "Name: ",
                    "Author: ",
                    "Maintainer: ",
                    "Description: ",
                    "Depiction: ",
                    "SileoDepiction: ",
                    "Homepage: ",
                    "Icon: ",
                ))
            ]
            rewritten.extend([
                f"Name: Neara ({variant})",
                "Author: GokuEn",
                "Maintainer: GokuEn",
                "Description: Independent NFC reader, saved-card library, NDEF writer, and NFC-A emulation for iOS 16+.",
                "Depiction: https://gokuencinar.github.io/GokuEnREPO/tweaks/Neara/depiction.html",
                "SileoDepiction: https://gokuencinar.github.io/GokuEnREPO/tweaks/Neara/depiction.json",
                "Homepage: https://gokuencinar.github.io/GokuEnREPO/tweaks/Neara/depiction.html",
                "Icon: https://raw.githubusercontent.com/Gokuencinar/GokuEnREPO/main/tweaks/Neara/assets/icon.png",
            ])
            block = "\n".join(rewritten)

    out.append(block)

path.write_text("\n\n".join(out) + ("\n" if out else ""))
PY

gzip -9 -c Packages > Packages.gz
zstd -19 -q -f Packages -o Packages.zst
