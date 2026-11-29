import SwiftUI

/// Holds selections, the current page, the countdown and the final answer.
/// Questions are shown one per page so the island always fits the screen.
@MainActor
final class IslandState: ObservableObject {
    let request: IslandRequest
    @Published var picked: [String: Set<String>] = [:]   // question -> labels
    @Published var otherText: [String: String] = [:]
    @Published var otherOpen: Set<String> = []
    @Published var page = 0
    @Published var remaining: Int
    @Published var visible = false
    @Published var soundOn: Bool
    /// Fade only, no scaling, when Reduce Motion is on.
    let reduceMotion = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
    var onFinish: ((IslandResponse) -> Void)?
    private var done = false

    init(request: IslandRequest) {
        self.request = request
        self.remaining = Int(request.timeout ?? 300)
        self.soundOn = request.soundOn ?? true
    }

    var questions: [IslandQuestion] { request.questions }
    var isPermission: Bool { request.kind == "permission" }

    func toggleSound() {
        soundOn.toggle()
        IslandConfig.setSound(soundOn, at: request.configPath)
    }
    var current: IslandQuestion { questions[page] }
    var isLast: Bool { page == questions.count - 1 }
    var isMulti: Bool { current.multiSelect ?? false }

    /// Number-key shortcuts only when they can't collide with typing.
    var shortcutsEnabled: Bool { !otherOpen.contains(current.question) }

    /// Single-select pages advance on click, so they only need a button
    /// when the user is typing an "Other" answer.
    var showPrimary: Bool { isMulti || otherOpen.contains(current.question) }
    var primaryTitle: String { isLast ? "Submit" : "Next" }
    var canAdvance: Bool { answer(for: current) != nil }

    func isPicked(_ q: IslandQuestion, _ label: String) -> Bool {
        picked[q.question]?.contains(label) ?? false
    }

    func tap(_ q: IslandQuestion, _ label: String) {
        if q.multiSelect ?? false {
            var set = picked[q.question] ?? []
            if set.contains(label) { set.remove(label) } else { set.insert(label) }
            picked[q.question] = set
            return
        }
        otherOpen.remove(q.question)
        picked[q.question] = [label]
        advance()
    }

    func toggleOther(_ q: IslandQuestion) {
        if otherOpen.contains(q.question) {
            otherOpen.remove(q.question)
        } else {
            otherOpen.insert(q.question)
            if !(q.multiSelect ?? false) { picked[q.question] = [] }
        }
    }

    func answer(for q: IslandQuestion) -> String? {
        var parts = q.options.map(\.label).filter { isPicked(q, $0) }
        let other = (otherText[q.question] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if otherOpen.contains(q.question), !other.isEmpty { parts.append(other) }
        return parts.isEmpty ? nil : parts.joined(separator: ", ")
    }

    /// Next / Submit button and the Return key.
    func primary() {
        guard canAdvance else { return }
        advance()
    }

    func back() { if page > 0 { page -= 1 } }

    private func advance() {
        if isLast { submit() } else { page += 1 }
    }

    func submit() {
        if let missing = questions.firstIndex(where: { answer(for: $0) == nil }) {
            page = missing
            return
        }
        var answers: [String: String] = [:]
        for q in questions { answers[q.question] = answer(for: q) }
        finish(IslandResponse(status: "answered", answers: answers))
    }

    /// "Answer in terminal" / clicking the ping: jump to the session's tab, then close.
    func useTerminal() {
        request.focusTerminal()
        finish(IslandResponse(status: "terminal"))
    }

    /// Close without moving focus (the ping's ✕).
    func dismiss() { finish(IslandResponse(status: "dismissed")) }

    var focusLabel: String { request.focusLabel ?? "Go to terminal" }

    func tick() {
        remaining -= 1
        if remaining <= 0 { finish(IslandResponse(status: "timeout")) }
    }

    private func finish(_ response: IslandResponse) {
        guard !done else { return }
        done = true
        onFinish?(response)
    }
}
