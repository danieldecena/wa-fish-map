import Testing
@testable import WAFishMap

struct UITestSeamTests {
    @Test func parsesEveryForm() {
        #expect(UITestSeam.parse("area:9") == .area("9"))
        #expect(UITestSeam.parse("river") == .river(nil))
        #expect(UITestSeam.parse("river:Skagit") == .river("Skagit"))
        #expect(UITestSeam.parse("lake") == .lake(nil))
        #expect(UITestSeam.parse("lake:Lake Washington") == .lake("Lake Washington"))
        #expect(UITestSeam.parse("pin") == .pin)
        #expect(UITestSeam.parse("pinInArea:9") == .pinInArea("9"))
    }

    @Test func aTypoReadsAsUnset() {
        #expect(UITestSeam.parse("Area:9") == nil)
        #expect(UITestSeam.parse("rivr") == nil)
        #expect(UITestSeam.parse("pinn") == nil)
        #expect(UITestSeam.parse("pin:9") == nil)
        #expect(UITestSeam.parse("site") == nil)
    }

    @Test func aMissingIdReadsAsUnsetWhereOneIsRequired() {
        #expect(UITestSeam.parse("area") == nil)
        #expect(UITestSeam.parse("area:") == nil)
        #expect(UITestSeam.parse("pinInArea") == nil)
        #expect(UITestSeam.parse("pinInArea:") == nil)
    }

    @Test func anEmptyIdReadsAsUnsetWhereOneIsOptional() {
        #expect(UITestSeam.parse("river:") == nil)
        #expect(UITestSeam.parse("lake:") == nil)
    }

    @Test func anEmptyOrAbsentValueReadsAsUnset() {
        #expect(UITestSeam.parse("") == nil)
        #expect(UITestSeam.parse(nil) == nil)
    }
}
