# AGENTS.md

Instructions for contributors and AI coding agents. This is the single source of agent instructions; `CLAUDE.md` imports it with `@AGENTS.md`.

## Project

`reset-radar` is a personal Apple-platform app for monitoring Codex and Claude Code allowance usage and reset times. It uses Swift apps for iOS, iPadOS, watchOS, and macOS plus a strict TypeScript Cloudflare relay.

Start with the [documentation index](docs/README.md). Product scope lives in [product-behavior.md](docs/product-behavior.md), setup and validation in the [contribution guide](docs/contribution-guide.md), and binding owner choices in [owner-decisions.md](docs/phase-1/owner-decisions.md).

## Agent workflow

- Work only on a clear task in the active milestone. Read its plan, relevant design docs, and applicable "Undecided" items first.
- Before implementation, add a verifiable checklist item to the milestone overview; check it only when evidence exists.
- Keep code, tests, and affected docs together. Run the complete gate in the [contribution guide](docs/contribution-guide.md).
- Run Apple simulator validation with approved host access when a coding-agent sandbox blocks
  CoreSimulator or user caches. Use the bounded Make targets and `make check-simulators`;
  do not rewrite `HOME`, erase simulator data, or purge caches to bypass service permissions.
  `make test-scripts` covers timeout/cancellation behavior. Keep independent gates against
  this checkout sequential; failed Xcode actions retain the diagnostic path they print.
- Before P1-M3 creates the executable scaffold, defer a structurally inapplicable gate check only by recording the command, blocker, and P1-M3 target. Report every other failure and leave the item unchecked. P1-M3 must pass the complete gate.
- Ask before building on an undecided item, changing dependencies or build tools, deleting user data, or broadly restructuring the repository. Other work within the approved task and milestone may proceed.
- Follow the active phase and milestone order in [roadmap.md](docs/roadmap.md) unless its plan says otherwise.

## Decided — ask before changing

The following sources are binding:

- **Scope and security:** [product behavior](docs/product-behavior.md) and [owner decisions](docs/phase-1/owner-decisions.md). Never copy provider credentials, use private consumer endpoints or API-key mode, invent manual values or reset rules.
- **Platforms and distribution:** [platform targets](docs/architecture.md#platform-targets) and [personal-use sideloading](docs/research/personal-use-sideloading.md). Build every Mac target and configuration for `arm64` only; never build or ship an `x86_64` Mac slice. Use the owner's free Apple account and Sideloadly; LiveContainer, App Store, and TestFlight distribution are excluded.
- **Interaction and language:** [UX GUI](docs/ux-gui.md), [information architecture](docs/ux-information-architecture.md), and [UX terms](docs/ux-terms.md). Show provider-reported percentage used, never percentage remaining. Per-window reset notifications and single-window iOS widgets/App Intent cover all valid provider-reported windows; the Lock Screen widget uses only the rectangular accessory family, and a saved additional-window choice resumes only for the same exact window ID. A stale five-hour Live Activity remains stale until its known reset, with dismissal on the next app execution or ActivityKit's lifetime limit.
- **System design:** [software architecture](docs/architecture.md) and its module documents. `ResetRadarKit` is a dependency-free local package following Domain ← Application ← adapters/UI ← composition roots; adapters never import each other.
- **Relay:** [relay architecture](docs/architecture/relay.md) and [Cloudflare research](docs/research/cloudflare-synchronization.md). Use strict TypeScript, npm, Wrangler, Workers Vitest, a SQLite-backed Durable Object, the included `workers.dev` hostname, ciphertext only, one authoritative Mac, and no APNs architecture or paid relay service.
- **Transport:** [wire profile](docs/architecture/transport.md#v1-wire-profile), [HTTP body profiles](docs/architecture/relay.md#protocol), and [owner decisions](docs/phase-1/owner-decisions.md). Preserve the strict canonical v1 envelope, snapshot, reader, and pairing encodings; the account-targeted manual-refresh and encrypted reader-profile operations are the approved clean-break `/v2` exceptions. Preserve operation-specific relay bodies and error codes, strong ETag, the 30-second pairing clock allowance, and the v1 sequence cap of `2^53 - 1`. Reader profiles are optional post-activation metadata, remain ciphertext at the relay, and can never gate or roll back pairing. The owner approved the two local Transport test-target dependencies and a macOS clipboard helper with an injected pasteboard interface.
- **Mac integration:** [Mac architecture](docs/architecture/mac-app.md), [Keychain research](docs/research/mac-keychain-access.md), and [ProviderAdapters](docs/architecture/provider-adapters.md). Use one stable Personal Team signature for Release builds and non-interactive Keychain access; reject ad-hoc Release builds. Reset Radar Settings directly edits the default Claude Code user settings file after exact preview and confirmation. A `bash $HOME/<script>` command is composable only under the narrow trust and synthetic-output checks in ProviderAdapters. Never replace an unsafe or unprovable command, and store only the prior status-line setting for restoration.
- **Process and license:** [development process](docs/development-process.md) and Apache-2.0 for all project code. Architecture documents contain no phase or milestone planning.
- **Scaffolding:** [repository layout](docs/architecture/repository-layout.md) and the [P1-M3 plan](docs/phase-1/milestone-03-scaffolding-overview.md). Generate the untracked `ResetRadar.xcodeproj` from the checked-in XcodeGen specification; never hand-maintain it. Use bundle prefix `com.unidentifiedstealthstartup`, main-app identifier `com.unidentifiedstealthstartup.ResetRadar`, and App Group `group.com.unidentifiedstealthstartup.ResetRadar`. Preserve the approved simulator models and install compatible iOS and watchOS runtimes at or above 27.0 rather than substituting models without a new owner decision.
- **Mac package:** `make rel-mac-package` creates `.build/mac/ResetRadarMac.zip` from the locally signed Release app and preserves an existing zip. `make rel-mac-install` always builds a fresh temporary signed Release package and installs to `/Applications/ResetRadarMac.app` by default, without reusing or replacing the distribution zip. Keep the stable Personal Team identity and arm64-only Mac binaries.
- **iPhone install:** `make rel-install-iphone` (alias `make install-iphone`) builds signed Release and `make dev-install-iphone` builds Development with signing enabled for that build only. Both install over the existing app on the paired iPhone with `devicectl`. Development keeps separate app data and pairing from Release. The Release target is the owner-requested direct alternative to Sideloadly. Never uninstall the app first, because that deletes its data.
- **App icons:** Regenerate the checked-in launcher artwork from its geometry with `swift Scripts/render-app-icon.swift`. Project generation checks Mac and Watch source catalogs with `Scripts/check-app-icons.py`. Mac packaging and installation verify compiled icon resources; IPA packaging verifies the embedded Watch icon and companion identifier before and after extraction. Keep icon checks ahead of replacing an installed Mac app. `Scripts/check-mac-helper.sh` requires the embedded status-line helper to run from a copied `bin/` path in `make check-mac-arch`, packaging, and installation.
- **Physical Watch run:** The generated `ResetRadarWatch` scheme uses signed Release for Xcode Run. Development remains unsigned for simulator builds and tests; do not install an unsigned `Development-watchos` product on a physical Watch. Only `make dev-install-iphone` signs Development, including the embedded Watch app.

Use **Codex** and **Claude Code** for the tracked products. Use **Codex app-server** and **Claude Code status line** only for acquisition sources; never shorten Claude Code to Claude or rename Codex to Codex CLI in product-facing text.

## Undecided — ask before inventing

No P1-M1, P1-M2, or P1-M7 owner question remains open. The conditional evidence gates in [owner-decisions.md](docs/phase-1/owner-decisions.md) are validation work, not permission to invent behavior when a test fails or exposes a new product choice.

## Code conventions

- Format with `swift-format`; do not hand-format.
- Keep `swiftlint --strict` free of warnings.
- Target only the OS versions in [Platform targets](docs/architecture.md#platform-targets); use SwiftUI and Swift concurrency over legacy APIs.
- Throw specific errors; do not swallow them with `try?` unless the failure is truly irrelevant.
- New dependencies require approval and an Apache-2.0-compatible license.

## Documentation

- `README.md` is user-facing; `AGENTS.md` holds contributor rules; `docs/` holds plans and design; `docs/archive/` holds inactive docs.
- Use lowercase kebab-case filenames. Start each doc with a title, `Status:` line, and one- to three-sentence summary; add it to [docs/README.md](docs/README.md).
- Update affected docs with code. Update `README.md` for user-visible changes and this file for tooling, commands, or decisions.
- Link instead of copying facts.
- Archive completed or superseded docs according to the [development process](docs/development-process.md). Archived docs are not maintained.
- Refer to archived docs as archived work or records, never as plans. Archived open work (see [P1-M2 open work](docs/archive/p1-m2-open-work.md)) is implemented and verified by the module that owns the related feature; do not track it as a milestone.

## Token efficiency

- Skip build/dependency output (`.build/`, `DerivedData/`, `.swiftpm/`, `xcuserdata/`), lockfiles, `LICENSE`, and `docs/archive/` unless needed. Search with `git grep` or `rg`.
- Start at `docs/README.md` and read only relevant docs or sections.
- Keep logs short. Run affected tests while iterating and the full gate once at the end.
- Make targeted edits, inspect `git diff --stat` before the full diff, and report concise results rather than raw logs.
