import AppKit
import SwiftUI

// decision-island: reads an IslandRequest JSON on stdin, shows it under the notch,
// prints an IslandResponse JSON on stdout and exits.

guard let request = IO.readRequest(), request.isNotice || !request.questions.isEmpty else {
    IO.finish(IslandResponse(status: "error"))
}

@MainActor
enum Island {
    static var controller: IslandController?

    static func start(_ request: IslandRequest) {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)   // no Dock icon, no menu bar takeover
        IslandStyle.applyAppearance(to: app)

        let state = IslandState(request: request)
        let controller = IslandController(state: state)
        self.controller = controller

        state.onFinish = { response in
            controller.hide { IO.finish(response) }
        }

        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            MainActor.assumeIsolated { state.tick() }
        }

        if let sound = request.sound, !sound.isEmpty {
            NSSound(named: NSSound.Name(sound))?.play()
        }

        controller.show(takeFocus: !request.isNotice)   // a ping never steals your typing
        app.run()
    }
}

MainActor.assumeIsolated { Island.start(request) }
