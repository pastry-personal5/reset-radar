# Reset Radar

See Codex and Claude Code allowance usage and reset times on-the-go.

*See what’s left. Know when it resets.*

### Fast by design

The Apple apps are built in native Swift and SwiftUI for a focused, responsive experience.

### Privacy first

Reset Radar never copies, stores, or sends provider credentials. Allowance snapshots and optional
device profiles are encrypted before relay storage.

### 100 % Free of Charge

No additional API fee is required. If you do sideloading, the supported personal-sideloading path does not require an
annual Apple Developer Program enrollment fee.

## Preview

<p align="center">
  Native SwiftUI experiences for the Mac and iPhone.
</p>

<p align="center">
  <img src="docs/images/reset-radar-mac-dark.jpeg" width="760" alt="Reset Radar on macOS in dark mode, showing account allowance windows and reset times with synthetic data.">
</p>

<p align="center">
  <sub><strong>macOS</strong> · Review every account and reset at a glance.</sub>
</p>

<p align="center">
  <img src="docs/images/reset-radar-home-dark.jpeg" width="310" alt="Reset Radar Home displayed on an iPhone 18 Pro Max in dark mode, showing synthetic Codex and Claude Code allowance rings.">
</p>

<p align="center">
  <sub><strong>iPhone</strong> · Your allowance windows, always close at hand.</sub>
</p>


## Documentation

- Build a signed Mac app archive with `make rel-mac-package` after setting up local Release signing;
  install the app from `.build/mac/ResetRadarMac.zip` using the [Mac installation guide](docs/mac-installation-and-recovery.md).
- Run `make rel-mac-install` to build and install a fresh signed Mac app to `/Applications`; use
  `rr` to launch it from a terminal. Existing distribution ZIPs are preserved and never reused by this target.
- [Documentation index](docs/README.md) — all active design, research, and planning documents.
- [Product behavior](docs/product-behavior.md) — approved scope and non-goals.
- [Product limitations](docs/product-limitations.md) — privacy, availability, and installation boundaries.
- [Installation and recovery](docs/mac-installation-and-recovery.md) — Collector Mac setup.
- [Sideloading guide](docs/user-guide-for-sideloading.md) — iPhone and iPad installation.
- [Contribution guide](docs/contribution-guide.md) — setup and validation; use `make gate`.

## Release notes

Unreleased

- Added a simple arc-and-dot app icon on Mac, iPhone, iPad, and Apple Watch.
- Mac Account Details shows the local weekday, date, and reset time on one line.
- Restored the Mac app icon and added Mac and Watch icon checks to packaging and installation.
- Fixed a race that could forward old usage to Apple Watch during Forget Mac cleanup.
- Alias edits can recover publication after an oversized snapshot when the updated snapshot fits.
- Delayed relay uploads retain the full refresh-request lifetime and accurate pairing timestamps.

Version v1.0.0

- Fixed a Mac menu-bar crash during allowance-status refresh.
- Removed the extra gap above the Mac main window's panes.

## License

Licensed under the Apache-2.0 license. See [LICENSE](LICENSE).
