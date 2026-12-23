import MapKit
import UIKit

/// The whole world, drawn dark, with the lit shape cut out.
final class SpotlightDimPolygon: MKPolygon {}

/// One ring of the lit shape. Drawn three times, in this order, so the white
/// line is never covered: the glow outside the path, a dark casing, the line.
final class SpotlightOutlinePolygon: MKPolygon {
    enum Layer { case glow, casing, line }
    var layer: Layer = .line

    /// MapKit only asks a renderer to draw tiles that touch the overlay's
    /// bounds, so a glow that reaches past the shape needs bounds that do too.
    override var boundingMapRect: MKMapRect {
        let rect = super.boundingMapRect
        guard layer == .glow else { return rect }
        let margin = max(rect.size.width, rect.size.height) * 0.5
        return rect.insetBy(dx: -margin, dy: -margin)
    }
}

/// A river's lit line, drawn as a casing and then a white line above the dim.
final class SpotlightLine: MKMultiPolyline {
    var isCasing = false
}

/// Draws a light halo outward from the path and nothing inside it, so the lit
/// shape keeps its own colours. Stacked strokes of falling width stand in for a
/// blur: a CGContext shadow drew nothing in a map tile's context.
final class SpotlightGlowRenderer: MKPolygonRenderer {
    static let reachPoints: CGFloat = 10
    private static let passes = 5

    override func draw(_ mapRect: MKMapRect, zoomScale: MKZoomScale, in context: CGContext) {
        if path == nil { createPath() }
        guard let path else { return }
        context.saveGState()
        // The path is relative to the overlay's bounds origin, as MapKit's own
        // path drawing translates it; the tile rect is in absolute map points.
        let origin = point(for: overlay.boundingMapRect.origin)
        context.translateBy(x: origin.x, y: origin.y)
        // Even-odd over the tile and the path clips to everything outside the path.
        context.addRect(rect(for: mapRect).offsetBy(dx: -origin.x, dy: -origin.y).insetBy(dx: -1, dy: -1))
        context.addPath(path)
        context.clip(using: .evenOdd)
        context.setLineJoin(.round)
        for pass in (1...Self.passes).reversed() {
            // A stroke is centred on the path, so only half its width shows
            // outside it.
            let reach = Self.reachPoints * CGFloat(pass) / CGFloat(Self.passes)
            context.setLineWidth(2 * reach / zoomScale)
            context.setStrokeColor(UIColor.white.withAlphaComponent(0.12).cgColor)
            context.addPath(path)
            context.strokePath()
        }
        context.restoreGState()
    }
}

enum SpotlightStyle {
    /// Black over the map. The dark map is tinted and busy, so its dim is the
    /// stronger of the two; Increase Contrast strengthens both.
    static func dimAlpha(dark: Bool, increasedContrast: Bool) -> CGFloat {
        switch (dark, increasedContrast) {
        case (true, false): 0.58
        case (true, true): 0.70
        case (false, false): 0.40
        case (false, true): 0.52
        }
    }

    static func outlineWidth(increasedContrast: Bool) -> CGFloat {
        increasedContrast ? 2.5 : 1.5
    }

    /// The casing shows 1 pt either side of the line.
    static func casingWidth(increasedContrast: Bool) -> CGFloat {
        outlineWidth(increasedContrast: increasedContrast) + 2
    }
}

enum SpotlightOverlays {
    static let circleSegments = 64

    /// The overlays for one selection, in the order they must be added: the dim
    /// first, then whatever is drawn above it.
    static func overlays(for state: SpotlightState) -> [MKOverlay] {
        switch state.shape {
        case .rings(let rings):
            return dim(holes: rings) + outlines(of: rings)
        case .circle(let center, let radiusMeters):
            let ring = SpotlightModel.ring(center: center, radiusMeters: radiusMeters, segments: circleSegments)
            return dim(holes: [ring]) + outlines(of: [ring])
        case .line(let lines):
            let polylines = lines.filter { $0.count >= 2 }.map { line -> MKPolyline in
                let coordinates = line.map(\.clLocationCoordinate)
                return MKPolyline(coordinates: coordinates, count: coordinates.count)
            }
            return dim(holes: []) + [true, false].map { casing in
                let overlay = SpotlightLine(polylines)
                overlay.isCasing = casing
                return overlay
            }
        }
    }

    private static func dim(holes rings: [[LonLat]]) -> [MKOverlay] {
        let world = MKMapRect.world
        let corners = [MKMapPoint(x: world.minX, y: world.minY), MKMapPoint(x: world.maxX, y: world.minY),
                       MKMapPoint(x: world.maxX, y: world.maxY), MKMapPoint(x: world.minX, y: world.maxY)]
        let holes = rings.compactMap { ring -> MKPolygon? in
            guard ring.count > 2 else { return nil }
            let coordinates = ring.map(\.clLocationCoordinate)
            return MKPolygon(coordinates: coordinates, count: coordinates.count)
        }
        return [SpotlightDimPolygon(points: corners, count: corners.count,
                                    interiorPolygons: holes.isEmpty ? nil : holes)]
    }

    private static func outlines(of rings: [[LonLat]]) -> [MKOverlay] {
        let usable = rings.filter { $0.count > 2 }
        return [SpotlightOutlinePolygon.Layer.glow, .casing, .line].flatMap { layer in
            usable.map { ring -> MKOverlay in
                let coordinates = ring.map(\.clLocationCoordinate)
                let outline = SpotlightOutlinePolygon(coordinates: coordinates, count: coordinates.count)
                outline.layer = layer
                return outline
            }
        }
    }

    /// nil for any overlay that is not part of a spotlight. The colours are
    /// resolved here, for the appearance given, so a trait change has to rebuild
    /// the overlays to be seen.
    static func renderer(for overlay: MKOverlay, dark: Bool, increasedContrast: Bool) -> MKOverlayRenderer? {
        if overlay is SpotlightDimPolygon {
            let renderer = MKPolygonRenderer(overlay: overlay)
            renderer.fillColor = UIColor.black.withAlphaComponent(
                SpotlightStyle.dimAlpha(dark: dark, increasedContrast: increasedContrast))
            renderer.strokeColor = .clear
            return renderer
        }
        if let outline = overlay as? SpotlightOutlinePolygon {
            if outline.layer == .glow { return SpotlightGlowRenderer(overlay: overlay) }
            let renderer = MKPolygonRenderer(overlay: overlay)
            renderer.fillColor = .clear
            apply(casing: outline.layer == .casing, to: renderer, increasedContrast: increasedContrast)
            return renderer
        }
        if let line = overlay as? SpotlightLine {
            let renderer = MKMultiPolylineRenderer(multiPolyline: line)
            apply(casing: line.isCasing, to: renderer, increasedContrast: increasedContrast)
            return renderer
        }
        return nil
    }

    /// White on a dark casing: never a rating colour and never the accent.
    private static func apply(casing: Bool, to renderer: MKOverlayPathRenderer, increasedContrast: Bool) {
        renderer.strokeColor = casing ? UIColor.black.withAlphaComponent(0.55) : .white
        renderer.lineWidth = casing
            ? SpotlightStyle.casingWidth(increasedContrast: increasedContrast)
            : SpotlightStyle.outlineWidth(increasedContrast: increasedContrast)
        renderer.lineJoin = .round
        renderer.lineCap = .round
    }
}
