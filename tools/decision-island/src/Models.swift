import Foundation

/// One answer button.
struct IslandOption: Codable, Hashable {
    let label: String
    let description: String?
}

/// One question shown in the island. `detail` is an optional monospaced block
/// (used for the command / file a permission prompt is about).
struct IslandQuestion: Codable, Identifiable {
    var id: String { question }
    let question: String
    let header: String?
    let detail: String?
    let options: [IslandOption]
    let multiSelect: Bool?
    let allowOther: Bool?
}

/// What the hook sends on stdin.
struct IslandRequest: Codable {
    let kind: String            // "question" | "permission" | "notice"
    let title: String?
    let subtitle: String?
    var questions: [IslandQuestion] = []
    let message: String?        // notice body (idle ping)
    let timeout: Double?
    let sound: String?          // sound to play now ("" = none)
    let soundOn: Bool?          // global sound switch, drives the 🔊 button
    let configPath: String?     // where the 🔊 button writes its toggle
    let focusCommand: [String]? // argv that brings the session's terminal tab forward
    let focusLabel: String?     // e.g. "Go to Terminal", "Go to Orca"

    var isNotice: Bool { kind == "notice" }

    /// Runs `focusCommand` detached; it keeps running after the island exits.
    func focusTerminal() {
        guard let cmd = focusCommand, let exe = cmd.first else { return }
        let process = Process()
        process.executableURL = URL(fileURLWithPath: exe)
        process.arguments = Array(cmd.dropFirst())
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        try? process.run()
    }
}

/// What the island prints on stdout before exiting.
/// status: "answered" | "terminal" (user chose the terminal) | "timeout" | "error"
struct IslandResponse: Codable {
    let status: String
    var answers: [String: String] = [:]
}

enum IO {
    static func readRequest() -> IslandRequest? {
        let data = FileHandle.standardInput.readDataToEndOfFile()
        return try? JSONDecoder().decode(IslandRequest.self, from: data)
    }

    static func finish(_ response: IslandResponse) -> Never {
        if let data = try? JSONEncoder().encode(response) {
            FileHandle.standardOutput.write(data)
        }
        exit(0)
    }
}
