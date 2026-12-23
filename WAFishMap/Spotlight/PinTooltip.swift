import SwiftUI

/// Where the tapped pin and every other visible marker are on screen, in the
/// map view's own points.
struct SpotlightViewport: Equatable {
    let pin: CGRect
    let obstacles: [PinObstacle]
}

/// The small label beside a pin tapped inside a lit area: what it is and how it
/// rates. It has no pages; the docked card carries those.
struct PinTooltip: View {
    @ObserveInjection var redraw
    static let width: CGFloat = 220
    static let gap: CGFloat = 8

    let name: String
    let kind: String
    let rating: FishingRating?
    let isClosed: Bool
    let side: TooltipPlacement.Side
    let pointerX: CGFloat

    @Environment(\.colorSchemeContrast) private var contrast

    private var surface: AnyShapeStyle {
        contrast == .increased ? AnyShapeStyle(Color(.systemBackground)) : AnyShapeStyle(.regularMaterial)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(name).font(.subheadline.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 6) {
                if isClosed { ClosedBadge() } else { RatingBadge(rating: rating) }
                Text(kind).font(.caption).foregroundStyle(DS.Ink.fineprint)
            }
        }
        .padding(10)
        .frame(width: Self.width, alignment: .leading)
        .background(surface, in: RoundedRectangle(cornerRadius: 10))
        .overlay(alignment: side == .below ? .topLeading : .bottomLeading) { pointer }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("pinTooltip")
    }

    /// Only above and below point: beside the pin the label already touches it.
    @ViewBuilder private var pointer: some View {
        if side == .above || side == .below {
            Image(systemName: side == .above ? "arrowtriangle.down.fill" : "arrowtriangle.up.fill")
                .font(.system(size: 10))
                .foregroundStyle(surface)
                .frame(width: 14, height: 8)
                .offset(x: pointerX - 7, y: side == .above ? 8 : -8)
        }
    }
}
