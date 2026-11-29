import AppKit
import Combine
import SwiftUI

/// Borderless panel that can sit over the menu bar / notch and take key input
/// without activating the app (so the terminal keeps its focus afterwards).
final class IslandPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
    override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect { frameRect }
}

@MainActor
final class IslandController {
    let panel: IslandPanel
    let state: IslandState
    private let host: NSHostingView<IslandView>
    private let screen: NSScreen
    private var changeWatch: AnyCancellable?

    init(state: IslandState) {
        self.state = state
        screen = Self.pickScreen()
        host = NSHostingView(rootView: IslandView(state: state))
        host.sizingOptions = [.intrinsicContentSize]   // gives a real fittingSize, no window constraints
        panel = IslandPanel(
            contentRect: NSRect(x: 0, y: 0, width: 540, height: 300),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false                        // the card draws its own shadow
        panel.isMovable = false
        panel.level = NSWindow.Level(rawValue: NSWindow.Level.mainMenu.rawValue + 3)
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        panel.contentView = host
        fit()
        // Any state change (page, "Other…" field, selections) may change the height.
        changeWatch = state.objectWillChange.sink { [weak self] _ in
            DispatchQueue.main.async { MainActor.assumeIsolated { self?.fit() } }
        }
    }

    /// Prefer the built-in screen with a notch; fall back to the main screen.
    static func pickScreen() -> NSScreen {
        NSScreen.screens.first { $0.safeAreaInsets.top > 0 } ?? NSScreen.main ?? NSScreen.screens[0]
    }

    /// Height of the strip at the top that the card must not cover:
    /// the notch, or the menu bar on screens without one.
    static func topInset(of screen: NSScreen) -> CGFloat {
        let menuBar = screen.frame.maxY - screen.visibleFrame.maxY
        return max(screen.safeAreaInsets.top, menuBar)
    }

    /// Size the panel to the island's natural size, centered just below the
    /// notch, never taller than the screen.
    private func fit() {
        host.layoutSubtreeIfNeeded()
        let size = host.fittingSize
        guard size.width > 0, size.height > 0 else { return }
        let f = screen.frame
        let top = f.maxY - Self.topInset(of: screen) - IslandStyle.gapBelowNotch
        let height = min(size.height, top - f.minY - 20)
        let rect = NSRect(x: f.midX - size.width / 2, y: top - height,
                          width: size.width, height: height)
        if rect != panel.frame { panel.setFrame(rect, display: true) }
    }

    func show(takeFocus: Bool) {
        panel.orderFrontRegardless()
        if takeFocus { panel.makeKey() }
        withAnimation(.spring(response: 0.42, dampingFraction: 0.74)) { state.visible = true }
    }

    func hide(then done: @escaping () -> Void) {
        withAnimation(.easeIn(duration: 0.18)) { state.visible = false }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) { done() }
    }
}
