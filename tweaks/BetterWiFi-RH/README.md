# BetterWiFi RH

BetterWiFi RH adds extra Wi-Fi information and tools directly to the Wi-Fi section in iOS Settings.

## Features

- Extended information for the connected network
- Live signal monitor
- Signal history graph
- 2.4 GHz and 5 GHz channel analyzer
- Classic and advanced network filters
- Wi-Fi diagnostic tools
- Shuffle / PreferenceLoader integration
- English and Spanish interface
- No dedicated background daemon

## What's new in 1.3

- Added a 30-second test for random Wi-Fi drops.
- You can now save coverage walks, compare them by room and export them to Files.
- Fixed empty channel results and made it clearer when you’re looking at an older scan.
- Made the Wi-Fi list faster and cut down on extra scans.
- Improved DNS and IPv4/IPv6 diagnostics, and fixed which access point is shown on mesh networks.
- Disabled the 6 GHz filter on unsupported iPhones and removed the upper iOS limit for RootHide.

## What's new in 1.2~exp1

**Experimental public build.**

- Added advanced network topology analysis.
- Detects multiple access points sharing the same SSID.
- Adds possible mesh / multi-AP and band-steering detection.
- Shows connected AP, alternate APs, RSSI, channels, bands and roaming hints.

## What's new in 1.1.1

- Added support for arm64 devices on RootHide.

## What's new in 1.1

- Wi-Fi quality score and compact technical mode
- Extended signal history with min / average / max values
- IPv6, OUI and scan-age information
- Tap-to-copy and diagnostic sharing
- Improved filters and sorting, including 6 GHz

## Compatibility

Version **1.3** is available in three variants:

- **RootHide:** iOS 16 or later — `iphoneos-arm64e`
- **Dopamine rootless:** iOS 15–18 — `iphoneos-arm64`
- **Rootful:** iOS 15–17 — `iphoneos-arm`

## Install

Add GokuEnREPO to your package manager:

```
https://raw.githubusercontent.com/Gokuencinar/GokuEnREPO/main/
```

Then search for **BetterWiFi RH**.

[Changelog](CHANGELOG.md) · [Buy Me a Coffee](https://buymeacoffee.com/GokuEn)
