import SwiftUI

/// The black island that drops out of the notch. Shows one question per page.
struct IslandView: View {
    @ObservedObject var state: IslandState
    let topInset: CGFloat

    var body: some View {
        content
            .padding(.horizontal, 20)
            .padding(.top, topInset + 10)
            .padding(.bottom, state.request.isNotice ? 14 : 18)
            .frame(width: state.request.isNotice ? 420 : 540, alignment: .leading)
        .background(
            UnevenRoundedRectangle(bottomLeadingRadius: 28, bottomTrailingRadius: 28)
                .fill(Color.black)
        )
        .fixedSize(horizontal: false, vertical: true)
        .scaleEffect(x: state.visible ? 1 : 0.35, y: state.visible ? 1 : 0.1, anchor: .top)
        .opacity(state.visible ? 1 : 0)
        .environment(\.colorScheme, .dark)
    }

    @ViewBuilder private var content: some View {
        if state.request.isNotice {
            NoticeView(state: state)
        } else {
            VStack(alignment: .leading, spacing: 14) {
                header
                QuestionBlock(q: state.current, state: state)
                    .id(state.page)
                    .transition(.opacity)
                footer
            }
        }
    }

    private var header: some View {
        HStack(spacing: 8) {
            Image(systemName: state.isPermission ? "lock.shield.fill" : "sparkle")
                .foregroundStyle(islandAccent)
            Text(state.request.title ?? "Claude needs an answer")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
            if let sub = state.request.subtitle, !sub.isEmpty {
                Text("· \(sub)")
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.5))
                    .lineLimit(1)
            }
            Spacer()
            if state.questions.count > 1 {
                Text("\(state.page + 1) of \(state.questions.count)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.white.opacity(0.6))
            }
            Text("\(state.remaining)s")
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(.white.opacity(0.4))
            SoundButton(state: state)
        }
    }

    private var footer: some View {
        HStack(spacing: 12) {
            Button(action: state.useTerminal) {
                HStack(spacing: 6) {
                    Image(systemName: "terminal")
                    Text(state.focusLabel.replacingOccurrences(of: "Go to", with: "Answer in"))
                    Text("esc").font(.system(size: 10, design: .monospaced)).opacity(0.5)
                }
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.6))
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.cancelAction)

            Spacer()

            if state.questions.count > 1 { dots }

            if state.page > 0 {
                Button(action: state.back) {
                    Text("Back").font(.system(size: 12)).foregroundStyle(.white.opacity(0.7))
                }
                .buttonStyle(.plain)
            }

            if state.showPrimary {
                Button(action: state.primary) {
                    Text("\(state.primaryTitle)  ↩")
                        .font(.system(size: 12, weight: .semibold))
                        .padding(.horizontal, 14).padding(.vertical, 6)
                        .background(Capsule().fill(islandAccent.opacity(state.canAdvance ? 1 : 0.3)))
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
                .disabled(!state.canAdvance)
                .keyboardShortcut(.defaultAction)
            }
        }
    }

    /// Progress dots: filled = answered, ring = current page.
    private var dots: some View {
        HStack(spacing: 5) {
            ForEach(Array(state.questions.enumerated()), id: \.offset) { index, q in
                Circle()
                    .fill(state.answer(for: q) != nil ? islandAccent : Color.white.opacity(0.2))
                    .frame(width: 6, height: 6)
                    .overlay(Circle().stroke(.white.opacity(index == state.page ? 0.9 : 0), lineWidth: 1)
                        .frame(width: 9, height: 9))
            }
        }
    }
}
