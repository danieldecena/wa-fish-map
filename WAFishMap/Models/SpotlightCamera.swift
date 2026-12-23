import MapKit
import UIKit

/// Whether opening a selection should move the camera, and to what.
enum SpotlightCamera {
    enum Move: Equatable {
        case stay
        /// A rect to fit inside the insets.
        case fit(MKMapRect)

        static func == (a: Move, b: Move) -> Bool {
            switch (a, b) {
            case (.stay, .stay): true
            case (.fit(let a), .fit(let b)): MKMapRectEqualToRect(a, b)
            default: false
            }
        }
    }

    static func decide(shape: MKMapRect, visible: MKMapRect, mapSizePoints: CGSize,
                       insets: UIEdgeInsets, isPin: Bool) -> Move {
        guard mapSizePoints.width > 0, mapSizePoints.height > 0 else { return .stay }
        let perPointX = visible.width / mapSizePoints.width
        let perPointY = visible.height / mapSizePoints.height
        let clear = MKMapRect(
            x: visible.minX + insets.left * perPointX,
            y: visible.minY + insets.top * perPointY,
            width: visible.width - (insets.left + insets.right) * perPointX,
            height: visible.height - (insets.top + insets.bottom) * perPointY)
        // Anything with a size is zoomed to (spec decision 10). A pin, or a
        // shape with no size, only pans, and only when it is out of view.
        guard isPin || (shape.width == 0 && shape.height == 0) else { return .fit(shape) }
        if clear.contains(shape) { return .stay }
        let width = max(shape.width, clear.width)
        let height = max(shape.height, clear.height)
        return .fit(MKMapRect(x: shape.midX - width / 2, y: shape.midY - height / 2,
                              width: width, height: height))
    }

    static func boundingRect(of shape: LitShape) -> MKMapRect {
        let points: [LonLat] = switch shape {
        case .rings(let lines), .line(let lines): lines.flatMap { $0 }
        // Four segments are the circle's north, east, south and west points.
        case .circle(let center, let radiusMeters):
            SpotlightModel.ring(center: center, radiusMeters: radiusMeters, segments: 4)
        }
        return points.reduce(MKMapRect.null) {
            $0.union(MKMapRect(origin: MKMapPoint($1.clLocationCoordinate), size: MKMapSize(width: 0, height: 0)))
        }
    }
}
