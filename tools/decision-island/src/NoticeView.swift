import SwiftUI

/// Compact "Claude finished" island. Closes itself; a click closes it sooner.
struct NoticeView: View {
    @ObservedObject var state: IslandState

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 18))
                .foregroundStyle(islandAccent)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(state.request.title ?? "Claude finished")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.primary)
                    if let sub = state.request.subtitle, !sub.isEmpty {
                        Text("· \(sub)")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                if let msg = state.request.message, !msg.isEmpty {
                    Text(msg)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                HStack(spacing: 8) {
                    Text("Waiting for your next prompt")
                        .font(.system(size: 11))
                        .foregroundStyle(.tertiary)
                    Spacer(minLength: 0)
                    Button(action: state.useTerminal) {
                        Label(state.focusLabel, systemImage: "arrow.up.forward.app")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .modifier(PrimaryButton())
                    .controlSize(.small)
                }
                .padding(.top, 2)
            }
            VStack(spacing: 6) {
                CloseButton(state: state)
                SoundButton(state: state)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { state.useTerminal() }   // a click anywhere jumps there too
    }
}

/// A small round icon button. Not glass: it already sits on the glass card.
struct IconButton: View {
    let symbol: String
    let label: String
    let dimmed: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(dimmed ? AnyShapeStyle(.tertiary) : AnyShapeStyle(.secondary))
                .frame(width: 22, height: 22)
                .background(Circle().fill(.quaternary))
        }
        .buttonStyle(.plain)
        .help(label)
        .accessibilityLabel(label)
    }
}

/// ✕: close the ping without switching apps.
struct CloseButton: View {
    @ObservedObject var state: IslandState

    var body: some View {
        IconButton(symbol: "xmark", label: "Close", dimmed: false, action: state.dismiss)
    }
}

/// 🔊 / 🔇 toggle. Writes config.json so the choice sticks for future popups.
struct SoundButton: View {
    @ObservedObject var state: IslandState

    var body: some View {
        IconButton(symbol: state.soundOn ? "speaker.wave.2.fill" : "speaker.slash.fill",
                   label: state.soundOn ? "Mute Decision Island sounds" : "Turn Decision Island sounds on",
                   dimmed: !state.soundOn, action: state.toggleSound)
    }
}
