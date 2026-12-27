import SwiftUI

/// Small colored capsule showing the rating. `nil` renders neutral gray — used for
/// spots with no curated season data yet.
struct RatingBadge: View {
    @ObserveInjection var redraw
    let rating: FishingRating?

    private var color: Color { rating?.color ?? DS.Rating.unrated }
    private var label: String { rating?.label ?? "No data" }

    /// The label is deliberately *not* the rating colour.
    ///
    /// It used to be, on a 20% wash of that same colour, which put both sides
    /// of the contrast ratio on the same slider: the lighter the stop, the
    /// lighter its own background. Measured in light appearance every state
    /// failed 4.5:1 and Fair reached 1.38:1. Dark appearance passed throughout,
    /// because the wash over a near-black surface stays dark while the ramp
    /// colour stays bright -- which is why this was invisible to anyone
    /// testing in dark.
    ///
    /// `.primary` adapts to both appearances and leaves the ramp doing the job
    /// it is good at: the fill and the stroke still encode the rating, so no
    /// information is lost by taking it off the text.
    /// `RatingBadgeContrastTests` holds the measurements.
    static func labelColor(for rating: FishingRating?) -> Color {
        .primary
    }

    var body: some View {
        Text(label)
            .font(.caption.bold())
            // A rating word never breaks in two.
            .fixedSize()
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(color.opacity(0.2), in: Capsule())
            .foregroundStyle(Self.labelColor(for: rating))
            .accessibilityLabel(rating.map { "Rated \($0.label)" } ?? "No seasonal guidance")
            .overlay(Capsule().stroke(color, lineWidth: 1))
    }
}

/// The "Closed" capsule on a pier sheet.
///
/// Built like `RatingBadge`, for the same reason: white on opaque system gray
/// measured about 3.3:1. Primary ink on a light wash, with the stroke carrying
/// the shape.
struct ClosedBadge: View {
    @ObserveInjection var redraw
    static let labelColor: Color = .primary
    static let fill: Color = .gray
    static let washOpacity = 0.2

    var body: some View {
        Label("Closed", systemImage: "xmark.octagon.fill")
            .font(.caption.weight(.semibold))
            .foregroundStyle(Self.labelColor)
            .padding(.horizontal, 8).padding(.vertical, 3)
            .background(Self.fill.opacity(Self.washOpacity), in: Capsule())
            .overlay(Capsule().stroke(Self.fill, lineWidth: 1))
            .accessibilityIdentifier("closedBadge")
    }
}

/// Opens Apple Maps with driving directions to the spot. A maps.apple.com
/// link, not `MKMapItem`: its coordinate initializer is iOS 26 only and the
/// placemark one is deprecated there, while this app targets iOS 18.
struct DirectionsButton: View {
    @ObserveInjection var redraw
    let name: String
    let coordinate: LonLat

    /// iOS 18.4 adopted Apple's unified Maps URLs. Its `/directions` path lists no
    /// name parameter, so the spot's name rides only on the legacy link.
    static func url(name: String, coordinate: LonLat) -> URL? {
        let destination = "\(coordinate.latitude),\(coordinate.longitude)"
        if #available(iOS 18.4, *) {
            var components = URLComponents(string: "https://maps.apple.com/directions")
            components?.queryItems = [
                URLQueryItem(name: "destination", value: destination),
                URLQueryItem(name: "mode", value: "driving"),
            ]
            return components?.url
        }
        var components = URLComponents(string: "https://maps.apple.com/")
        components?.queryItems = [
            URLQueryItem(name: "daddr", value: destination),
            URLQueryItem(name: "dirflg", value: "d"),
            URLQueryItem(name: "q", value: name),
        ]
        return components?.url
    }

    var body: some View {
        if let url = Self.url(name: name, coordinate: coordinate) {
            Link(destination: url) {
                // The fill is pale in dark, where white words measured under 2:1.
                Label("Directions in Maps", systemImage: "car.fill")
                    .foregroundStyle(Color(.systemBackground))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("directionsButton")
        }
    }
}

/// Compact color key for the marker ratings.
struct RatingLegend: View {
    @ObserveInjection var redraw
    var body: some View {
        // One row where it fits; two on the narrow card; a list at the largest text.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                entries([.excellent, .good, .fair, .poor])
                noData
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 10) { entries([.excellent, .good, .fair]) }
                HStack(spacing: 10) {
                    entries([.poor])
                    noData
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                entries([.excellent, .good, .fair, .poor])
                noData
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Map key: red Prime, orange Good, yellow Fair, blue Slow, gray No data. "
            + "A pin with a small warning badge means the season may be closed, verify with WDFW; "
            + "a faded pin is closed.")
    }

    private func entries(_ ratings: [FishingRating]) -> some View {
        ForEach(ratings, id: \.rawValue) { r in
            entry(r.color, r.label)
        }
    }

    private var noData: some View { entry(.gray, "No data") }

    private func entry(_ color: Color, _ label: String) -> some View {
        HStack(spacing: 3) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label).font(DS.TypeScale.legend).foregroundStyle(DS.Ink.fineprint).fixedSize()
        }
    }
}

/// The MPA qualifier, shared by the launch and pier sheets. Shown above "What's
/// biting" so it is read before the guidance it qualifies.
///
/// `unavailable` gets its own row: a spot whose MPA check never ran must not
/// render identically to one that came back clear.
struct ProtectedAreaSection: View {
    @ObserveInjection var redraw
    let check: ProtectedAreaCheck

    var body: some View {
        switch check {
        case .inside(let mpa):
            VStack(alignment: .leading, spacing: 4) {
                Label(mpa.headline, systemImage: "exclamationmark.shield")
                    .font(.subheadline.weight(.semibold))
                Text(mpa.detailLine)
                    .font(.caption)
                if let url = mpa.detailURL {
                    Link("WDFW details", destination: url).font(.caption)
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.orange.opacity(0.14), in: RoundedRectangle(cornerRadius: 10))
        case .unavailable:
            VStack(alignment: .leading, spacing: 4) {
                Label("Protected-area check unavailable", systemImage: "questionmark.circle")
                    .font(.subheadline.weight(.semibold))
                Text("WDFW's protected-area layer didn't load, so this app can't say whether this spot sits in one. Check WDFW.")
                    .font(.caption)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.gray.opacity(0.14), in: RoundedRectangle(cornerRadius: 10))
        case .clear:
            EmptyView()
        }
    }
}

/// WDFW's own facts for the lake a launch sits on. Everything here is WDFW's
/// per-lake data, so it is true of the whole lake and bypasses the scoped notes
/// in `fisheries.json`.
struct LakeFactsSection: View {
    @ObserveInjection var redraw
    let lake: Lake

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Lake facts (WDFW)").font(.headline)
            Text(lake.name).font(.subheadline.weight(.semibold))
            if let acres = lake.acres {
                Label("\(acres.formatted(.number.precision(.fractionLength(0...1)))) acres", systemImage: "ruler")
            }
            if let elevation = lake.elevationFeet {
                Label("\(elevation.formatted()) ft elevation", systemImage: "mountain.2")
            }
            if let ramp = lake.boatRamp {
                Label("Boat ramp: \(ramp)", systemImage: "ferry")
            }
            if let access = lake.shorelineAccess {
                Label("Shoreline access: \(access)", systemImage: "figure.fishing")
            }
            if let management = lake.management {
                Label(management, systemImage: "building.columns")
            }
            if !lake.species.isEmpty {
                Label("WDFW lists: \(lake.species.joined(separator: ", "))", systemImage: "fish")
            }
            if let urlString = lake.websiteURL, let url = URL(string: urlString) {
                Link("WDFW lake page", destination: url)
            }
            Text("From WDFW's lowland lakes map (2014). Species listed are not a stocking or season guarantee.")
                .font(.caption)
                .foregroundStyle(DS.Ink.fineprint)
        }
        .font(.subheadline)
        .accessibilityIdentifier("lakeFactsSection")
    }
}

