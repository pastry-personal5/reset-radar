import ActivityKit
import ResetRadarApplication
import ResetRadarDomain
import ResetRadarUI
import SwiftUI
import WidgetKit

import struct ResetRadarScheduling.ResetActivityAttributes

struct ResetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: ResetActivityAttributes.self) { context in
            LockScreenView(reading: ActivityReading(context))
                .activitySystemActionForegroundColor(.primary)
        } dynamicIsland: { context in
            let reading = ActivityReading(context)
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    ReadingRing(reading: reading, diameter: 56)
                        .padding(.leading, 4)
                }
                DynamicIslandExpandedRegion(.center) {
                    AccountTitle(reading: reading)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    ResetCountdown(reading: reading, font: .title3)
                        .frame(maxHeight: .infinity)
                        .padding(.trailing, 4)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if reading.isStale {
                        StaleNote(reading: reading)
                    }
                }
            } compactLeading: {
                HStack(spacing: 4) {
                    if reading.isStale {
                        StaleSymbol()
                    } else {
                        MiniRing(fill: reading.display.fill ?? 0).frame(width: 14, height: 14)
                    }
                    Text(reading.percentText)
                        .font(.caption.weight(.semibold))
                        .monospacedDigit()
                        .lineLimit(1)
                }
                .foregroundStyle(reading.tint)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(reading.spokenPercentage)
            } compactTrailing: {
                CountdownText(resetsAt: reading.state.resetsAt)
                    .font(.caption.weight(.semibold))
            } minimal: {
                Group {
                    if reading.isStale {
                        StaleSymbol()
                    } else {
                        MiniRing(fill: reading.display.fill ?? 0)
                            .overlay {
                                Text(reading.percentText.dropLast())
                                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.6)
                                    .padding(3)
                            }
                    }
                }
                .foregroundStyle(reading.tint)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(reading.spokenPercentage)
            }
            .keylineTint(reading.tint)
        }
    }
}

/// One activity state in the presentation terms the app's rings use.
private struct ActivityReading {
    let state: ResetActivityAttributes.ContentState
    let isStale: Bool
    let display: AllowanceDisplay

    init(_ context: ActivityViewContext<ResetActivityAttributes>) {
        state = context.state
        let sourceStopped = state.sourceState != .reporting
        isStale = context.isStale || sourceStopped
        display = AllowanceDisplay(
            state: isStale
                ? .stale(reason: sourceStopped ? .sourceNotReporting : .observationOld) : .current,
            usedPercent: state.usedPercent, fractionDigits: state.fractionDigits,
            product: state.product)
    }

    var tint: Color { isStale ? .orange : .accentColor }
    var percentText: String { display.percentText ?? "—" }
    var spokenPercentage: String { "\(percentText) used" + (isStale ? ", Stale" : "") }

    var subtitle: String {
        let product = state.product.map(ReaderVocabulary.productName) ?? "Reset Radar"
        return "\(product) · \(windowName)"
    }

    private var windowName: String {
        switch state.window {
        case .standard(.fiveHour): "Five-hour"
        case .standard(.weekly): "Weekly"
        case .additional(let label?, _): label
        case .additional(nil, let minutes?): "\(minutes)-minute window"
        case .additional: "Additional window"
        }
    }
}

private struct LockScreenView: View {
    let reading: ActivityReading

    var body: some View {
        HStack(spacing: 14) {
            ReadingRing(reading: reading, diameter: 64)
            VStack(alignment: .leading, spacing: 4) {
                AccountTitle(reading: reading)
                if reading.isStale {
                    StaleNote(reading: reading)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            ResetCountdown(reading: reading, font: .title2)
        }
        .padding(16)
    }
}

private struct ReadingRing: View {
    let reading: ActivityReading
    let diameter: CGFloat

    var body: some View {
        AllowanceRing(display: reading.display, caption: "Used", diameter: diameter)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(reading.spokenPercentage)
    }
}

private struct AccountTitle: View {
    let reading: ActivityReading

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(reading.state.accountLabel)
                .font(.headline)
                .lineLimit(1)
                .truncationMode(.middle)
            Text(reading.subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct ResetCountdown: View {
    let reading: ActivityReading
    let font: Font

    var body: some View {
        VStack(alignment: .trailing, spacing: 1) {
            Text("Resets in").font(.caption2).foregroundStyle(.secondary)
            CountdownText(resetsAt: reading.state.resetsAt)
                .font(font.weight(.semibold))
            Text("at \(reading.state.resetsAt, style: .time)")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .lineLimit(1)
        .fixedSize()
        .accessibilityElement(children: .combine)
    }
}

private struct StaleNote: View {
    let reading: ActivityReading

    var body: some View {
        Label {
            Text("Stale · read at \(reading.state.observedAt, style: .time)")
        } icon: {
            StaleSymbol()
        }
        .font(.caption2)
        .foregroundStyle(.orange)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
    }
}

private struct StaleSymbol: View {
    var body: some View {
        Image(systemName: "exclamationmark.circle.fill").accessibilityLabel("Stale")
    }
}

private struct MiniRing: View {
    let fill: Double

    var body: some View {
        ZStack {
            Circle().stroke(.secondary.opacity(0.4), lineWidth: 3)
            Circle()
                .trim(from: 0, to: fill)
                .stroke(style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .padding(1.5)
    }
}

/// Timer text claims all offered width, so a hidden sample of the longest value sizes it.
private struct CountdownText: View {
    let resetsAt: Date

    var body: some View {
        Text("0:00:00")
            .hidden()
            .overlay(alignment: .trailing) {
                if resetsAt > .now {
                    Text(timerInterval: Date.now...resetsAt, countsDown: true)
                        .multilineTextAlignment(.trailing)
                } else {
                    Text("0:00")
                }
            }
            .monospacedDigit()
            .lineLimit(1)
    }
}

#if DEBUG
    extension ResetActivityAttributes {
        fileprivate static var preview: ResetActivityAttributes {
            let id = AccountID(hex: String(repeating: "0a", count: AccountID.byteCount))!
            return ResetActivityAttributes(
                accountWindow: AccountWindow(accountID: id, window: .fiveHour),
                windowID: WindowID(
                    accountID: id, product: .codex, scope: nil, limitID: "synthetic",
                    durationMinutes: 300),
                startedAt: .now)
        }
    }

    extension ResetActivityAttributes.ContentState {
        fileprivate static func preview(
            _ label: String, percent: Double, product: ProductID = .codex, minutes: Double,
            source: SourceState = .reporting
        ) -> Self {
            Self(
                usedPercent: percent, resetsAt: .now.addingTimeInterval(minutes * 60),
                observedAt: .now.addingTimeInterval(-900), accountLabel: label, product: product,
                window: .standard(.fiveHour), sourceState: source, fractionDigits: 0)
        }
        fileprivate static var current: Self { preview("Work", percent: 42, minutes: 192) }
        fileprivate static var stale: Self {
            preview(
                "Personal research account", percent: 100, product: .claudeCode, minutes: 48,
                source: .sourceOffline)
        }
    }

    #Preview("Lock Screen", as: .content, using: ResetActivityAttributes.preview) {
        ResetLiveActivity()
    } contentStates: {
        ResetActivityAttributes.ContentState.current
        ResetActivityAttributes.ContentState.stale
    }

    #Preview(
        "Expanded", as: .dynamicIsland(.expanded), using: ResetActivityAttributes.preview
    ) {
        ResetLiveActivity()
    } contentStates: {
        ResetActivityAttributes.ContentState.current
        ResetActivityAttributes.ContentState.stale
    }

    #Preview("Compact", as: .dynamicIsland(.compact), using: ResetActivityAttributes.preview) {
        ResetLiveActivity()
    } contentStates: {
        ResetActivityAttributes.ContentState.current
        ResetActivityAttributes.ContentState.stale
    }

    #Preview("Minimal", as: .dynamicIsland(.minimal), using: ResetActivityAttributes.preview) {
        ResetLiveActivity()
    } contentStates: {
        ResetActivityAttributes.ContentState.current
        ResetActivityAttributes.ContentState.stale
    }
#endif
