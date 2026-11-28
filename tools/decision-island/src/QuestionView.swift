import SwiftUI

/// Header chip, question text, optional detail block, option buttons, "Other…".
struct QuestionBlock: View {
    let q: IslandQuestion
    @ObservedObject var state: IslandState
    @FocusState private var otherFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let header = q.header, !header.isEmpty {
                Text(header.uppercased())
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(islandAccent)
                    .padding(.horizontal, 7).padding(.vertical, 2)
                    .background(Capsule().fill(islandAccent.opacity(0.18)))
            }
            Text(q.question)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(5)
                .fixedSize(horizontal: false, vertical: true)
            if let detail = q.detail, !detail.isEmpty {
                Text(detail)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.85))
                    .lineLimit(8)
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 8).fill(Color.white.opacity(0.07)))
            }
            ForEach(Array(q.options.enumerated()), id: \.offset) { index, option in
                OptionButton(
                    index: index + 1,
                    option: option,
                    selected: state.isPicked(q, option.label),
                    multi: q.multiSelect ?? false,
                    shortcut: state.shortcutsEnabled ? index + 1 : nil
                ) { state.tap(q, option.label) }
            }
            if q.allowOther ?? false { otherRow }
        }
    }

    @ViewBuilder private var otherRow: some View {
        if state.otherOpen.contains(q.question) {
            TextField("Type your answer…", text: Binding(
                get: { state.otherText[q.question] ?? "" },
                set: { state.otherText[q.question] = $0 }
            ))
            .textFieldStyle(.plain)
            .font(.system(size: 13))
            .foregroundStyle(.white)
            .padding(.horizontal, 10).padding(.vertical, 8)
            .background(RoundedRectangle(cornerRadius: 10).fill(Color.white.opacity(0.10)))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(islandAccent, lineWidth: 1))
            .focused($otherFocused)
            .onAppear { otherFocused = true }
            .onSubmit { state.submit() }
        } else {
            Button { state.toggleOther(q) } label: {
                Label("Other…", systemImage: "pencil")
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.6))
                    .padding(.horizontal, 10).padding(.vertical, 4)
            }
            .buttonStyle(.plain)
        }
    }
}

/// A full-width answer button: number badge, label, description.
struct OptionButton: View {
    let index: Int
    let option: IslandOption
    let selected: Bool
    let multi: Bool
    let shortcut: Int?
    let action: () -> Void
    @State private var hover = false

    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 10) {
                Text("\(index)")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .frame(width: 20, height: 20)
                    .background(Circle().fill(selected ? islandAccent : Color.white.opacity(0.12)))
                    .foregroundStyle(.white)
                VStack(alignment: .leading, spacing: 2) {
                    Text(option.label)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.white)
                    if let d = option.description, !d.isEmpty {
                        Text(d)
                            .font(.system(size: 11))
                            .foregroundStyle(.white.opacity(0.55))
                            .lineLimit(3)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 0)
                if multi {
                    Image(systemName: selected ? "checkmark.square.fill" : "square")
                        .foregroundStyle(selected ? islandAccent : .white.opacity(0.4))
                }
            }
            .padding(.horizontal, 10).padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 10)
                .fill(Color.white.opacity(selected ? 0.16 : (hover ? 0.10 : 0.05))))
            .overlay(RoundedRectangle(cornerRadius: 10)
                .stroke(selected ? islandAccent : .clear, lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hover = $0 }
        .modifier(NumberShortcut(number: shortcut))
    }
}

private struct NumberShortcut: ViewModifier {
    let number: Int?
    func body(content: Content) -> some View {
        if let n = number, n < 10 {
            content.keyboardShortcut(KeyEquivalent(Character(String(n))), modifiers: [])
        } else {
            content
        }
    }
}
