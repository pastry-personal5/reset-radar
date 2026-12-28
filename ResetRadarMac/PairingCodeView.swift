import ResetRadarApplication
import SwiftUI

struct DeviceLimitWarning: View {
    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 3) {
                Text("Too many devices").font(.body.weight(.semibold))
                Text(
                    "The relay allows up to \(PairReader.maximumReaders) iPhones and iPads, "
                        + "including codes awaiting pairing. Revoke a device under Paired Devices "
                        + "before pairing another."
                )
                .wrapsInMainPane()
            }
        } icon: {
            Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
        .accessibilityElement(children: .combine)
    }
}

struct PairingCodeView: View {
    let encoded: String
    let confirmationCode: String?

    var body: some View {
        HStack(spacing: 32) {
            Image(nsImage: QRCode.image(for: encoded))
                .interpolation(.none)
                .resizable()
                .frame(width: 180, height: 180)
                .accessibilityLabel("Pairing QR code")
            if let confirmationCode {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Pairing Confirmation Code")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    Text(confirmationCode)
                        .font(.system(size: 120, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .speechSpellsOutCharacters()
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}
