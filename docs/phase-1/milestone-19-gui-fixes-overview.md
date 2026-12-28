# P1-M19 — GUI fixes

Status: Active

Fix the GUI problems the owner reports. The milestone stays open until the owner explicitly approves closing it.

## Entry criteria

- The owner requested this milestone on 2026-12-28. Use the implemented P1-M17 and P1-M18 GUI as the baseline. Their open verification stays with those milestones.

## Scope

- Only GUI fixes the owner requests. Add each request to the checklist below before implementing it.
- Provider acquisition, allowance semantics, transport, and relay behavior are outside this milestone.

## Requested fixes

Requested on 2026-12-28 for Mac Settings, Relay & Pairing. The [implementation sequence](milestone-19-gui-fixes-architecture.md) describes the approach.

- [x] When the relay already holds its maximum of three devices, the pairing card shows a warning that names the limit and the way to free a place. A pairing attempt the relay rejects for the same reason shows that warning, not the generic relay-setup message.
- [x] The pairing card shows the six-digit Pairing Confirmation Code in very large digits to the right of the QR code.

Requested on 2026-12-28 for the iPhone Reset Live Activity:

- [x] The Lock Screen and expanded Dynamic Island show the Allowance Ring, alias, product, window, countdown, and reset clock time in a padded, balanced layout. Compact and minimal presentations stay narrow and readable. A stale reading keeps its value and is marked by a symbol, text, and color.

## Completion checklist

- [ ] Every requested fix is listed above, implemented, and checked with evidence.
- [ ] Affected docs, including the [GUI spec](../ux-gui.md), match the shipped behavior.
- [ ] The complete [contribution gate](../contribution-guide.md) passes.
- [ ] The owner explicitly approves closing the milestone. Passing checks or completing every listed fix does not close it.

## Implementation evidence

- On 2026-12-28, `make gate` passed with both pairing fixes: 797 Mac, 590 iPhone, 590 iPad, 495 Watch, and 33 relay tests. `PairingDeviceLimitTests` covers the rejected attempt and which readers count toward the limit.
- Offscreen SwiftUI renders in light and dark appearance showed the full warning text and a 120 pt six-digit code, including a leading zero, to the right of the QR code. The live Settings window and VoiceOver have not been checked.
- On 2026-12-28, the iPhone 18 Pro Max simulator ran real Reset Live Activities from the synthetic reader. Screenshots showed the Lock Screen card in light and dark appearance and the compact and expanded Dynamic Island. Stale styling was forced through a temporary code change, and the minimal view was inspected inside the compact island because iOS shows it only beside another app's activity. A physical iPhone, VoiceOver, and larger text sizes have not been checked.
- After the Live Activity change, one `make gate` run stopped in the iPhone suite because the simulator failed to launch the app (`No such process`). `make test-iphone-ipad` then passed with 589 iPhone tests, one iPad-only skip, and 590 iPad tests. All other gate stages passed: 797 Mac, 495 Watch, and 33 relay tests.
