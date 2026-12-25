import CoreGraphics

/// Every other visible pin, cluster and marine-area tag, as the screen
/// rectangle it draws in.
struct PinObstacle: Equatable {
    let rect: CGRect
    let isLit: Bool
    /// An "MA 9" tag. Covering one is better than covering any pin.
    var isAreaTag = false
}

struct TooltipPlacement: Equatable {
    enum Side: CaseIterable { case above, below, left, right }
    let frame: CGRect
    let side: Side
    /// Where the pointer sits along the top or bottom edge, in the frame's own
    /// coordinates, aimed at the pin.
    let pointerX: CGFloat
    let coveredLit: Int
    let coveredDimmed: Int
}

/// Where the tapped pin's label goes. It never covers a pin while any position
/// is clear (spec, 2026-12-13).
enum TooltipPlacer {
    static func place(pin: CGRect, obstacles: [PinObstacle], dockedCard: CGRect?,
                      screen: CGRect, tooltipSize: CGSize, gap: CGFloat) -> TooltipPlacement {
        let sides: [TooltipPlacement.Side] = pin.midY > screen.midY
            ? [.above, .below, .left, .right] : [.below, .above, .left, .right]
        // Every side as it is first, then each slid along itself a step at a time.
        let slides: [CGFloat] = [0] + stride(from: step, through: max(tooltipSize.width, tooltipSize.height) / 2,
                                             by: step).flatMap { [-$0, $0] }
        let candidates = slides.flatMap { slide in
            sides.map { ($0, frame(beside: pin, side: $0, slide: slide, size: tooltipSize, gap: gap, screen: screen)) }
        }
        let allowed = candidates.filter { _, frame in
            screen.contains(frame) && !frame.intersects(pin) && !(dockedCard.map(frame.intersects) ?? false)
        }
        let placed = (allowed.isEmpty ? Array(candidates.prefix(1)) : allowed).map { side, frame in
            let hit = obstacles.filter { $0.rect.intersects(frame) }
            let covered = hit.filter { !$0.isAreaTag }
            let lit = covered.filter(\.isLit).count
            let placement = TooltipPlacement(frame: frame, side: side,
                                    pointerX: min(max(pin.midX - frame.minX, pointerMargin),
                                                  frame.width - pointerMargin),
                                    coveredLit: lit, coveredDimmed: covered.count - lit)
            return (placement: placement, rank: (covered.count, lit, hit.count - covered.count))
        }
        // Fewest pins, then fewest lit ones, then fewest area tags; `min` keeps
        // the earliest of equals, which is the nearest. There is always at least
        // one candidate.
        return placed.min { $0.rank < $1.rank }!.placement
    }

    private static let step: CGFloat = 12
    private static let pointerMargin: CGFloat = 14

    /// The frame on one side of the pin, kept on screen along that side.
    private static func frame(beside pin: CGRect, side: TooltipPlacement.Side, slide: CGFloat,
                              size: CGSize, gap: CGFloat, screen: CGRect) -> CGRect {
        func clamp(_ value: CGFloat, _ low: CGFloat, _ high: CGFloat) -> CGFloat {
            min(max(value, low), max(low, high))
        }
        let x = clamp(pin.midX - size.width / 2 + slide, screen.minX, screen.maxX - size.width)
        let y = clamp(pin.midY - size.height / 2 + slide, screen.minY, screen.maxY - size.height)
        let origin = switch side {
        case .above: CGPoint(x: x, y: pin.minY - gap - size.height)
        case .below: CGPoint(x: x, y: pin.maxY + gap)
        case .left: CGPoint(x: pin.minX - gap - size.width, y: y)
        case .right: CGPoint(x: pin.maxX + gap, y: y)
        }
        return CGRect(origin: origin, size: size)
    }
}
