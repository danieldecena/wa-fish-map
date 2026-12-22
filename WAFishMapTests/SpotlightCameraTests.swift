import MapKit
import Testing
import UIKit
@testable import WAFishMap

struct SpotlightCameraTests {
    // A 400 x 800 pt map showing 4000 x 8000 map points: 10 to a screen point.
    private let visible = MKMapRect(x: 0, y: 0, width: 4000, height: 8000)
    private let size = CGSize(width: 400, height: 800)
    private let insets = UIEdgeInsets(top: 100, left: 20, bottom: 200, right: 20)
    // Which leaves x 200...3800 and y 1000...6000 clear of the card and padding.

    private func decide(_ shape: MKMapRect, isPin: Bool = false) -> SpotlightCamera.Move {
        SpotlightCamera.decide(shape: shape, visible: visible, mapSizePoints: size, insets: insets, isPin: isPin)
    }

    @Test func aSmallShapeInViewIsStillZoomedTo() {
        let shape = MKMapRect(x: 500, y: 2000, width: 1000, height: 1000)
        #expect(decide(shape) == .fit(shape))
    }

    @Test func aPinAlreadyClearOfTheCardDoesNotMoveTheCamera() {
        #expect(decide(MKMapRect(x: 500, y: 2000, width: 10, height: 10), isPin: true) == .stay)
    }

    @Test func aShapeUnderTheCardIsFitted() {
        let shape = MKMapRect(x: 500, y: 5500, width: 1000, height: 1000)
        #expect(decide(shape) == .fit(shape))
    }

    @Test func aShapeLargerThanTheScreenIsFitted() {
        let shape = MKMapRect(x: -5000, y: -5000, width: 20000, height: 20000)
        #expect(decide(shape) == .fit(shape))
    }

    @Test func aPinPansWithoutZoomingIn() {
        let pin = MKMapRect(x: 3900, y: 7000, width: 10, height: 10)
        #expect(decide(pin, isPin: true) == .fit(MKMapRect(x: 2105, y: 4505, width: 3600, height: 5000)))
    }

    @Test func aShapeWithNoSizeIsNeverZoomedInTo() {
        let point = MKMapRect(x: 3900, y: 7000, width: 0, height: 0)
        #expect(decide(point) == .fit(MKMapRect(x: 2100, y: 4500, width: 3600, height: 5000)))
    }

    @Test func aMapWithNoSizeYetStaysPut() {
        let move = SpotlightCamera.decide(shape: MKMapRect(x: 9000, y: 0, width: 10, height: 10), visible: visible,
                                          mapSizePoints: .zero, insets: insets, isPin: false)
        #expect(move == .stay)
    }

    @Test func theBoundsOfAShapeHoldEveryPoint() {
        let ring = [LonLat(longitude: -122.6, latitude: 47.4), LonLat(longitude: -122.4, latitude: 47.6),
                    LonLat(longitude: -122.5, latitude: 47.5)]
        for shape in [LitShape.rings([ring]), .line([ring]),
                      .circle(center: LonLat(longitude: -122.5, latitude: 47.5), radiusMeters: 12_000)] {
            let bounds = SpotlightCamera.boundingRect(of: shape)
            for point in ring {
                #expect(bounds.contains(MKMapPoint(point.clLocationCoordinate)))
            }
        }
    }
}
