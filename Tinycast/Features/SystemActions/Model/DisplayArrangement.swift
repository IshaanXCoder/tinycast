import CoreGraphics

/// Where the built-in and one external display sit relative to each other.
enum DisplayArrangement: Sendable {
    /// Built-in on the left, external on the right, bottoms aligned.
    case side
    /// External on the left, built-in on the right, bottoms aligned.
    case sideReverse
    /// External on top, built-in centred below it.
    case vertical

    /// Global (y-down) origins, shifted so the main display stays at (0, 0) and keeps the menu bar.
    func origins(
        builtIn: CGSize, external: CGSize, builtInIsMain: Bool
    ) -> (builtIn: CGPoint, external: CGPoint) {
        let (b, e): (CGPoint, CGPoint)
        switch self {
        case .side:
            b = CGPoint(x: 0, y: external.height - builtIn.height)
            e = CGPoint(x: builtIn.width, y: 0)
        case .sideReverse:
            b = CGPoint(x: external.width, y: external.height - builtIn.height)
            e = .zero
        case .vertical:
            b = CGPoint(x: ((external.width - builtIn.width) / 2).rounded(), y: external.height)
            e = .zero
        }
        let main = builtInIsMain ? b : e
        return (
            CGPoint(x: b.x - main.x, y: b.y - main.y),
            CGPoint(x: e.x - main.x, y: e.y - main.y)
        )
    }
}
