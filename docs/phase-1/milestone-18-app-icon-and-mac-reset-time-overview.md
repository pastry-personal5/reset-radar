# P1-M18 — App icon and Mac Reset Time

Status: Active

Give Reset Radar a simple abstract app icon across Apple platforms. Show the full weekday and local reset time on one line in Mac Account Details.

## Entry criteria

- The owner instructed M18 implementation to start on 2026-12-07. Use the implemented P1-M17 Account Details layout as the baseline while M17's remaining verification proceeds.

## Scope

- Replace the Mac, iPhone, iPad, and Apple Watch app icons with one original geometric mark. Start with a broken circle and a single offset dot as a design candidate. Use flat color, deliberate spacing, and a recognizable silhouette. Draw it by hand as vector geometry and export the existing catalog sizes. Keep the final geometry and palette open until the mark is reviewed at actual icon sizes.
- In Mac Account Details, show each known Reset Time on a single line with a full localized weekday, a calendar date, and the local clock time. Retain the relative time on the same line where it fits. For example, the value could read “Monday, Dec 7 at 9:30 AM · 2 hr” in English. The absolute value takes priority at narrow widths. Keep “Not reported” when the provider supplied no reset.
- The scope covers app launcher icons and the Mac Window Details reset row. Home rows, menu-bar artwork, notifications, widgets, complications, and mobile detail formatting are outside this milestone.

## Completion checklist

- [x] Export the hand-drawn icon to the existing Mac, iOS, and Watch catalog slots, and wire the localized one-line reset presentation into the Mac Window Details card.
- [x] Review the Finder-resolved Mac icon, the iPhone and iPad launcher icons, and the Watch app launcher. The mark is recognizable at the smallest Mac slot (16 pt), fits the Watch mask, and has clear contrast in light and dark previews.
- [x] Verify that the signed Release IPA at the default output path contains the updated iPhone, iPad, and Watch launcher icons.
- [ ] Confirm the icon in the live Mac Dock.
- [x] The Mac Reset Time row fits on one line at the narrowest supported detail-pane width in the preview. The full weekday and clock time are visible, including in a locale with longer weekday names.
- [ ] Verify that live VoiceOver reads the Reset Time label and full value.
- [x] Verify the display for standard and additional windows, a passed reset, and a missing reset. Verify that changing the Mac time zone across midnight updates both the weekday and clock time for the same reported instant.
- [x] Record visual and packaging evidence, pass the complete [contribution gate](../contribution-guide.md), and update the [GUI spec](../ux-gui.md) with the shipped design and Mac behavior.
- [ ] At the owner's 2026-12-28 request, `make rel-install-iphone` (alias `make install-iphone`) and `make dev-install-iphone` build the signed Release and Development apps and install and launch them on the paired iPhone.

## Implementation evidence

- On 2026-12-07, `make gate` passed on the host. The Mac suite passed 795 tests, the iPhone suite passed 589 and skipped its iPad-only split Home test, the iPad suite passed 590, and the Watch suite passed 495. Relay tests, type checking, and deployment dry run passed. After adding main-actor isolation to the new test, `make check-format lint test-mac` passed with 795 Mac tests and no warning from the test.
- Source icon validation passed. Fresh signed Mac and iOS packages passed their bundle and icon checks, including the companion Watch icon in the IPA. The Mac and Watch source catalogs retain all required slots. The iOS and Watch icons are opaque 1024 px PNGs.
- `make rel-ipa` preserved the existing `.build/ipa/ResetRadar.ipa`. Its extracted signature and companion bundle checks passed. The iPhone, iPad, and Watch `AppIcon` rendition digests and bundle references matched freshly compiled source catalogs. The standalone iPhone and iPad icon PNGs matched pixel for pixel after decoding.
- The contribution gate rerun stopped with one iPad UI test failure. The test did not observe the invalid Pairing Package message in [ReaderHomeUITests.swift](../../ResetRadarUITests/ReaderHomeUITests.swift#L43). The Mac and iPhone suites passed, and `make test-watch relay-ci` passed separately.
- Offscreen SwiftUI renders showed one-line reset values in English and German, a passed reset, and “Not reported” for an unknown reset. At 250 pt, the German row kept the complete absolute value and omitted the relative time. The Mac regression test verifies the full weekday and clock time for one instant in Los Angeles and Seoul across local midnight. Both standard and additional windows use the same reset row through `MacWindowDetailsCard`.
- The system-resolved icon from the extracted signed Mac package and its compiled `AppIcon.icns` both showed the arc and dot at 16, 32, and 64 pt on light and dark backgrounds.
- The iPhone 18 Pro Max and iPad Air 11-inch (M4) simulators showed the updated icon in the App Library. The iPhone also showed it in Spotlight. The Apple Watch Series 11 (42mm) simulator showed the mark within the circular launcher mask.
- The row supplies an explicit accessibility label and complete value. The offscreen AppKit harness could not observe that accessibility element, so live VoiceOver verification remains open.
