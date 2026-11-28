import SwiftUI

/// Compact "Claude finished" island. Closes itself; a click closes it sooner.
struct NoticeView: View {
    @ObservedObject var state: IslandState

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 18))
                .foregroundStyle(islandAccent)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(state.request.title ?? "Claude finished")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)
                    if let sub = state.request.subtitle, !sub.isEmpty {
                        Text("· \(sub)")
                            .font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.5))
                            .lineLimit(1)
                    }
                }
                if let msg = state.request.message, !msg.isEmpty {
                    Text(msg)
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.7))
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                HStack(spacing: 8) {
                    Text("Waiting for your next prompt")
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.4))
                    Spacer(minLength: 0)
                    Button(action: state.useTerminal) {
                        Label(state.focusLabel, systemImage: "arrow.up.forward.app")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 10).padding(.vertical, 4)
                            .background(Capsule().fill(islandAccent))
                    }
                    .buttonStyle(.plain)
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

/// ✕: close the ping without switching apps.
struct CloseButton: View {
    @ObservedObject var state: IslandState

    var body: some View {
        Button(action: state.dismiss) {
            Image(systemName: "xmark")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.white.opacity(0.6))
                .frame(width: 22, height: 22)
                .background(Circle().fill(Color.white.opacity(0.08)))
        }
        .buttonStyle(.plain)
        .help("Close")
    }
}

/// 🔊 / 🔇 toggle. Writes config.json so the choice sticks for future popups.
struct SoundButton: View {
    @ObservedObject var state: IslandState

    var body: some View {
        Button(action: state.toggleSound) {
            Image(systemName: state.soundOn ? "speaker.wave.2.fill" : "speaker.slash.fill")
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(state.soundOn ? 0.7 : 0.4))
                .frame(width: 22, height: 22)
                .background(Circle().fill(Color.white.opacity(0.08)))
        }
        .buttonStyle(.plain)
        .help(state.soundOn ? "Mute Decision Island sounds" : "Turn Decision Island sounds on")
    }
}
