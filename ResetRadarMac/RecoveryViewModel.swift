import Foundation

@MainActor
final class RecoveryViewModel: ObservableObject {
    @Published private(set) var signing: SigningOutcome
    @Published private(set) var secrets: SecretAvailability = .available
    private let signingCheck: SigningCheck
    private let recordedTeamIdentifier: () -> String?
    private let secretCache: SessionSecretCache
    private let development: Bool

    init(
        signingCheck: SigningCheck, recordedTeamIdentifier: @escaping () -> String?,
        secretCache: SessionSecretCache, development: Bool = false
    ) {
        self.signingCheck = signingCheck
        self.recordedTeamIdentifier = recordedTeamIdentifier
        self.secretCache = secretCache
        self.development = development
        signing = signingCheck.evaluate(recordedTeamIdentifier: recordedTeamIdentifier())
    }

    func refresh() async {
        signing = signingCheck.evaluate(recordedTeamIdentifier: recordedTeamIdentifier())
        secrets = await secretCache.availability
    }

    var recoveryCopy: String {
        if development {
            return secrets == .available
                ? "Development uses separate local data and relay secrets. "
                    + "A Personal Team Release build is required for the installed collector."
                : "Development relay secrets cannot be read without interaction. "
                    + "Unlock the login keychain and retry; Reset Radar will never prompt."
        }
        return switch signing {
        case .valid where secrets == .available:
            "Signing and non-interactive Keychain access are available."
        case .changedTeam:
            "The signing identity changed. Rebuild with the recorded identity, "
                + "or set up the relay again and re-pair every reader."
        case .adHoc, .missingTeam, .unreadable:
            "This build cannot prove the required signing identity. "
                + "Install a Personal Team Release build before using relay secrets."
        case .valid:
            "The login keychain is locked or denied non-interactive access. "
                + "Unlock it and retry; Reset Radar will never prompt."
        }
    }
}
