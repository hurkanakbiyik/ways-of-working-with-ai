import SwiftUI

/// Header chip, question text, optional detail block, option buttons, "Other…".
struct QuestionBlock: View {
    let q: IslandQuestion
    @ObservedObject var state: IslandState
    @FocusState private var otherFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let header = q.header, !header.isEmpty {
                Text(header)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.primary)
                    .padding(.horizontal, 8).padding(.vertical, 2)
                    .background(Capsule().fill(islandAccent.opacity(0.28)))
            }
            Text(q.question)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.primary)
                .lineLimit(5)
                .fixedSize(horizontal: false, vertical: true)
            if let detail = q.detail, !detail.isEmpty {
                Text(detail)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundStyle(.primary)
                    .lineLimit(8)
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: IslandStyle.innerRadius, style: .continuous)
                        .fill(.quinary))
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
            .foregroundStyle(.primary)
            .padding(.horizontal, 10).padding(.vertical, 8)
            .background(RoundedRectangle(cornerRadius: IslandStyle.innerRadius, style: .continuous)
                .fill(.quinary))
            .overlay(RoundedRectangle(cornerRadius: IslandStyle.innerRadius, style: .continuous)
                .stroke(islandAccent, lineWidth: 1))
            .focused($otherFocused)
            .onAppear { otherFocused = true }
            .onSubmit { state.submit() }
        } else {
            Button { state.toggleOther(q) } label: {
                Label("Other…", systemImage: "pencil")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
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
                    .background(Circle().fill(selected ? AnyShapeStyle(islandAccent) : AnyShapeStyle(.quaternary)))
                    .foregroundStyle(selected ? AnyShapeStyle(.white) : AnyShapeStyle(.primary))
                VStack(alignment: .leading, spacing: 2) {
                    Text(option.label)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.primary)
                    if let d = option.description, !d.isEmpty {
                        Text(d)
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                            .lineLimit(3)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 0)
                if multi {
                    Image(systemName: selected ? "checkmark.square.fill" : "square")
                        .foregroundStyle(selected ? AnyShapeStyle(islandAccent) : AnyShapeStyle(.tertiary))
                }
            }
            .padding(.horizontal, 10).padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: IslandStyle.innerRadius, style: .continuous)
                .fill(rowFill))
            .overlay(RoundedRectangle(cornerRadius: IslandStyle.innerRadius, style: .continuous)
                .stroke(selected ? islandAccent : .clear, lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hover = $0 }
        .modifier(NumberShortcut(number: shortcut))
    }

    /// Selected rows take a light accent tint; others a quiet system fill.
    private var rowFill: AnyShapeStyle {
        if selected { return AnyShapeStyle(islandAccent.opacity(0.16)) }
        return hover ? AnyShapeStyle(.quaternary) : AnyShapeStyle(.quinary)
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
