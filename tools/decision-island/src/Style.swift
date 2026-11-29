import AppKit
import SwiftUI

/// Look of the island: Liquid Glass on macOS 26 and later, the standard
/// popover material on older versions. Set DECISION_ISLAND_CLASSIC=1 to see
/// the older look on a newer Mac.
enum IslandStyle {
    /// Corner radius of the card. Rows inside use `cornerRadius - padding`,
    /// so their corners are concentric with the card's corners.
    static let cornerRadius: CGFloat = 26
    static let padding: CGFloat = 16
    static var innerRadius: CGFloat { cornerRadius - padding }
    /// Space between the bottom of the menu bar (or notch) and the card.
    static let gapBelowNotch: CGFloat = 6

    static let classic = ProcessInfo.processInfo.environment["DECISION_ISLAND_CLASSIC"] == "1"

    static var usesGlass: Bool {
        if #available(macOS 26.0, *) { return !classic }
        return false
    }

    /// Follows the system appearance. DECISION_ISLAND_APPEARANCE=light or dark
    /// forces one, for testing and screenshots.
    @MainActor static func applyAppearance(to app: NSApplication) {
        switch ProcessInfo.processInfo.environment["DECISION_ISLAND_APPEARANCE"] {
        case "light": app.appearance = NSAppearance(named: .aqua)
        case "dark": app.appearance = NSAppearance(named: .darkAqua)
        default: break
        }
    }
}

/// The accent for the selected option and the primary button.
/// It has light and dark variants, each with an increased contrast version.
let islandAccent = Color(nsColor: NSColor(name: "DecisionIslandAccent") { appearance in
    let match = appearance.bestMatch(from: [
        .aqua, .darkAqua, .accessibilityHighContrastAqua, .accessibilityHighContrastDarkAqua,
    ])
    switch match {
    case .darkAqua:
        return NSColor(srgbRed: 0.88, green: 0.50, blue: 0.37, alpha: 1)
    case .accessibilityHighContrastDarkAqua:
        return NSColor(srgbRed: 0.96, green: 0.62, blue: 0.48, alpha: 1)
    case .accessibilityHighContrastAqua:
        return NSColor(srgbRed: 0.60, green: 0.26, blue: 0.14, alpha: 1)
    default:
        return NSColor(srgbRed: 0.78, green: 0.38, blue: 0.24, alpha: 1)
    }
})

/// The card behind the island's content.
struct IslandCard: ViewModifier {
    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: IslandStyle.cornerRadius, style: .continuous)
        if #available(macOS 26.0, *), IslandStyle.usesGlass {
            // Regular glass: it keeps text readable over any background.
            GlassEffectContainer {
                content.glassEffect(.regular, in: shape)
            }
        } else {
            content
                .background(MaterialBackground(cornerRadius: IslandStyle.cornerRadius))
                .overlay(shape.strokeBorder(Color.primary.opacity(0.12), lineWidth: 0.5))
        }
    }
}

/// The main action: prominent glass on macOS 26, bordered prominent before.
struct PrimaryButton: ViewModifier {
    func body(content: Content) -> some View {
        if #available(macOS 26.0, *), IslandStyle.usesGlass {
            content.buttonStyle(.glassProminent).tint(islandAccent)
        } else {
            content.buttonStyle(.borderedProminent).tint(islandAccent)
        }
    }
}

/// Standard behind-window material, used before macOS 26.
struct MaterialBackground: NSViewRepresentable {
    let cornerRadius: CGFloat

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = .popover
        view.blendingMode = .behindWindow
        view.state = .active
        view.maskImage = Self.mask(radius: cornerRadius)
        return view
    }

    func updateNSView(_ view: NSVisualEffectView, context: Context) {}

    /// A stretchable rounded-rectangle mask.
    static func mask(radius: CGFloat) -> NSImage {
        let edge = radius * 2 + 1
        let image = NSImage(size: NSSize(width: edge, height: edge), flipped: false) { rect in
            NSColor.black.setFill()
            NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
            return true
        }
        image.capInsets = NSEdgeInsets(top: radius, left: radius, bottom: radius, right: radius)
        image.resizingMode = .stretch
        return image
    }
}
