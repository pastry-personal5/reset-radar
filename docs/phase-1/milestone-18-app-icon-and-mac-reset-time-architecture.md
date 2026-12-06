# P1-M18 — App icon and Mac Reset Time implementation sequence

Status: Active

Use the existing asset catalogs and the Mac Window Details card for the two GUI changes. The [milestone overview](milestone-18-app-icon-and-mac-reset-time-overview.md) defines the acceptance checks.

1. Draw and preview the icon at actual display sizes before exporting. Use the existing `AppIcon.appiconset` in `ResetRadarMac`, `ResetRadar`, and `ResetRadarWatch`. Populate every existing Mac 1× and 2× slot and the universal 1024 px iOS and Watch slots. Leave enough inset for the platform masks, especially the Watch circle.
2. Update `MacWindowDetailsCard` in `ResetRadarMac/MacAccountDetailsView.swift`. Format `resetsAt` with a locale-aware date format that requests a full weekday and uses the system's current time zone. Keep the existing relative-time behavior in a horizontal arrangement, giving the absolute value priority when space is tight. Use a compact date style or adjust spacing within the card if needed to keep the full weekday and clock time legible. Follow the existing [time-zone decisions](owner-decisions.md#time-zone-and-scheduling-semantics).
3. Verify the Mac view with synthetic data, including the narrowest detail pane and a reset near local midnight. Add focused coverage for weekday and time-zone formatting if the existing tests cannot catch a regression. Use the approved reference simulator destinations for mobile visual checks.
4. Run the full contribution gate. Verify freshly built signed packages with `make rel-mac-package` and `make rel-ipa`, including the Watch icon embedded in the IPA. If the default Mac distribution ZIP already exists, run `Scripts/package-mac-app.sh` with a fresh temporary output path after project generation. If the default IPA already exists, set `IPA_PACKAGE` to a fresh output path when invoking `make rel-ipa`. Record the commands and results in the milestone overview and bring the GUI spec up to date at close-out.
