# P1-M19 — GUI fixes implementation sequence

Status: Active

Implement each owner-requested fix in the existing views and view models. The [milestone overview](milestone-19-gui-fixes-overview.md) defines the acceptance checks.

1. **Device limit warning.** The relay enforces the [three-reader cap](../architecture/relay.md) and stays the authority. `RelaySettingsView` warns when the reconciled roster fills the cap or when `PairReader` reports `readerCapReached`. Pending and unknown readers count; readers missing on the relay do not. The pending reader behind the QR code on screen does not trigger the warning. The pairing button stays enabled because the roster can be out of date.
2. **Large confirmation code.** `PairingCodeView` places the unchanged `confirmationCode` beside the QR code. VoiceOver reads it digit by digit.
3. **Reset Live Activity.** Rebuild the views in `ResetRadarWidgets/ResetLiveActivity.swift` around the shared `AllowanceRing`. Activity content, eligibility, stale rules, and lifecycle do not change. Size the timer text to its longest value because system timer text otherwise claims all available width.
4. Cover the limit rule and the rejected attempt with Mac tests, inspect a rendered pairing card and each Live Activity presentation, then run the full contribution gate.
