import CoreGraphics
import Testing
@testable import WAFishMap

struct TooltipPlacementTests {
    private let screen = CGRect(x: 0, y: 0, width: 400, height: 800)
    private let size = CGSize(width: 200, height: 60)

    private func pin(_ x: CGFloat, _ y: CGFloat) -> CGRect { CGRect(x: x - 15, y: y - 15, width: 30, height: 30) }

    private func place(_ pin: CGRect, _ obstacles: [PinObstacle] = [], card: CGRect? = nil) -> TooltipPlacement {
        TooltipPlacer.place(pin: pin, obstacles: obstacles, dockedCard: card,
                            screen: screen, tooltipSize: size, gap: 8)
    }

    private func block(_ rect: CGRect, lit: Bool = true) -> PinObstacle { PinObstacle(rect: rect, isLit: lit) }

    @Test func aPinLowOnTheScreenIsLabelledAboveWithThePointerOnIt() {
        let placement = place(pin(200, 600))
        #expect(placement.side == .above)
        #expect(placement.frame == CGRect(x: 100, y: 517, width: 200, height: 60))
        #expect(placement.pointerX == 100)
    }

    @Test func aPinHighOnTheScreenIsLabelledBelow() {
        let placement = place(pin(200, 200))
        #expect(placement.side == .below)
        #expect(placement.frame.minY == 223)
    }

    @Test func aPinAboveSendsTheLabelToTheOtherSide() {
        let placement = place(pin(200, 600), [block(CGRect(x: 190, y: 540, width: 30, height: 30))])
        #expect(placement.side == .below)
        #expect(placement.coveredLit == 0 && placement.coveredDimmed == 0)
    }

    @Test func withAboveAndBelowTakenItGoesBeside() {
        let placement = place(pin(100, 400), [
            block(CGRect(x: 90, y: 340, width: 20, height: 20)),
            block(CGRect(x: 90, y: 440, width: 20, height: 20)),
        ])
        #expect(placement.side == .right)
        #expect(placement.frame.minX == 123)
    }

    @Test(arguments: [CGPoint(x: 5, y: 600), CGPoint(x: 395, y: 600), CGPoint(x: 200, y: 10)])
    func theLabelStaysOnScreenAndThePointerInsideIt(point: CGPoint) {
        let placement = place(pin(point.x, point.y))
        #expect(screen.contains(placement.frame))
        #expect(placement.pointerX >= 0 && placement.pointerX <= size.width)
    }

    @Test func theDockedCardIsNeverCovered() {
        // High on the screen the label would go below, where the card is.
        let card = CGRect(x: 65, y: 230, width: 270, height: 180)
        let placement = place(pin(200, 200), card: card)
        #expect(!placement.frame.intersects(card))
        #expect(placement.side == .above)
    }

    @Test func touchingAPinIsNotCoveringIt() {
        // Ends exactly where the label above the pin begins.
        let placement = place(pin(200, 600), [block(CGRect(x: 180, y: 487, width: 30, height: 30))])
        #expect(placement.side == .above)
    }

    @Test func withNoClearPlaceItCoversADimmedPinBeforeALitOne() {
        // One dimmed pin in every position above, one lit pin in every other.
        var obstacles = [block(CGRect(x: 0, y: 517, width: 400, height: 60), lit: false)]
        obstacles.append(block(CGRect(x: 0, y: 623, width: 400, height: 60)))
        obstacles.append(block(CGRect(x: 0, y: 578, width: 184, height: 44)))
        obstacles.append(block(CGRect(x: 216, y: 578, width: 184, height: 44)))
        let placement = place(pin(200, 600), obstacles)
        #expect(placement.side == .above)
        #expect(placement.coveredDimmed == 1 && placement.coveredLit == 0)
    }

    @Test func itMovesOffAnAreaTagWhenAnotherPlaceIsClear() {
        let tag = PinObstacle(rect: CGRect(x: 180, y: 535, width: 40, height: 18), isLit: false, isAreaTag: true)
        let placement = place(pin(200, 600), [tag])
        #expect(!placement.frame.intersects(tag.rect))
        #expect(placement.coveredLit == 0 && placement.coveredDimmed == 0)
    }

    @Test func itCoversTwoAreaTagsBeforeOnePin() {
        // A dimmed pin in every position above, lit pins beside, two tags below.
        let tags = [100, 260].map {
            PinObstacle(rect: CGRect(x: $0, y: 640, width: 60, height: 18), isLit: false, isAreaTag: true)
        }
        let placement = place(pin(200, 600), tags + [
            block(CGRect(x: 0, y: 517, width: 400, height: 60), lit: false),
            block(CGRect(x: 0, y: 578, width: 184, height: 44)),
            block(CGRect(x: 216, y: 578, width: 184, height: 44)),
        ])
        #expect(placement.side == .below)
        #expect(placement.coveredDimmed == 0, "a tag is not counted as a pin")
    }

    @Test func theSameInputAlwaysGivesTheSamePlace() {
        let obstacles = [block(CGRect(x: 190, y: 540, width: 30, height: 30))]
        #expect(place(pin(200, 600), obstacles) == place(pin(200, 600), obstacles))
    }
}
