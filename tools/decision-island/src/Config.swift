import Foundation

/// Reads and writes ~/.claude/decision-island/config.json for the in-island 🔊 toggle.
/// Only touches `sound.enabled`; every other key is kept as-is.
enum IslandConfig {
    static func setSound(_ on: Bool, at path: String?) {
        guard let path else { return }
        let url = URL(fileURLWithPath: path)
        var root: [String: Any] = [:]
        if let data = try? Data(contentsOf: url),
           let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            root = obj
        }
        var sound: [String: Any]
        if let dict = root["sound"] as? [String: Any] {
            sound = dict
        } else if let name = root["sound"] as? String {    // old format: "sound": "Glass"
            sound = ["name": name]
        } else {
            sound = [:]
        }
        sound["enabled"] = on
        root["sound"] = sound
        if let out = try? JSONSerialization.data(withJSONObject: root,
                                                 options: [.prettyPrinted, .sortedKeys]) {
            try? out.write(to: url, options: .atomic)
        }
    }
}
