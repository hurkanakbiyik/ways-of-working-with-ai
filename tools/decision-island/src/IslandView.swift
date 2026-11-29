import SwiftUI

/// The glass card that drops down from the notch. Shows one question per page.
struct IslandView: View {
    @ObservedObject var state: IslandState

    private var shown: Bool { state.visible }
    private var scaled: Bool { !shown && !state.reduceMotion }

    var body: some View {
        content
            .padding(IslandStyle.padding)
            .frame(width: state.request.isNotice ? 420 : 540, alignment: .leading)
            .modifier(IslandCard())
            .fixedSize(horizontal: false, vertical: true)
            .scaleEffect(x: scaled ? 0.6 : 1, y: scaled ? 0.3 : 1, anchor: .top)
            .opacity(shown ? 1 : 0)
            .padding(.horizontal, 24)      // room for the glass shadow
            .padding(.bottom, 28)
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
                .accessibilityHidden(true)
            Text(state.request.title ?? "Claude needs an answer")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.primary)
            if let sub = state.request.subtitle, !sub.isEmpty {
                Text("· \(sub)")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer()
            if state.questions.count > 1 {
                Text("\(state.page + 1) of \(state.questions.count)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            Text("\(state.remaining)s")
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(.tertiary)
                .accessibilityLabel("\(state.remaining) seconds left")
            SoundButton(state: state)
        }
    }

    private var footer: some View {
        HStack(spacing: 12) {
            Button(action: state.useTerminal) {
                HStack(spacing: 6) {
                    Image(systemName: "terminal")
                    Text(state.focusLabel.replacingOccurrences(of: "Go to", with: "Answer in"))
                    Text("esc").font(.system(size: 10, design: .monospaced)).foregroundStyle(.tertiary)
                }
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.cancelAction)

            Spacer()

            if state.questions.count > 1 { dots }

            if state.page > 0 {
                Button(action: state.back) {
                    Text("Back").font(.system(size: 12)).foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }

            if state.showPrimary {
                Button(action: state.primary) {
                    Text("\(state.primaryTitle)  ↩")
                        .font(.system(size: 12, weight: .semibold))
                        .padding(.horizontal, 4)
                }
                .modifier(PrimaryButton())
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
                    .fill(state.answer(for: q) != nil ? AnyShapeStyle(islandAccent) : AnyShapeStyle(.quaternary))
                    .frame(width: 6, height: 6)
                    .overlay(Circle().stroke(.primary.opacity(index == state.page ? 0.8 : 0), lineWidth: 1)
                        .frame(width: 9, height: 9))
            }
        }
        .accessibilityLabel("Question \(state.page + 1) of \(state.questions.count)")
    }
}
