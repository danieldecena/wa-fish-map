import Foundation
import Testing
@testable import WAFishMap

/// How the view's selection state moves on each kind of tap, and how the UI test
/// seam maps onto it. The rules are pure so they are asserted here rather than
/// only through a map view.
struct SpotlightWiringTests {
    private static func lit(_ ids: Set<String>) -> SpotlightState {
        SpotlightState(shape: .circle(center: LonLat(longitude: -122.5, latitude: 47.5), radiusMeters: 100),
                       memberIDs: ids)
    }

    private static let area = SpotlightSelection.area("10")

    // MARK: Pin taps

    @Test func aPinTapWithNothingOpenSelectsThatPin() {
        let next = SpotlightSelectionState().afterPinTap("a", spotlight: nil)
        #expect(next == SpotlightSelectionState(selection: .pin("a"), focusedPinID: nil))
    }

    @Test(arguments: [
        SpotlightSelection.area("10"), .river("Skagit"), .lake("Lake|1|2"),
    ])
    func aMemberPinInsideALitSelectionFocusesItAndKeepsTheSelection(_ selection: SpotlightSelection) {
        let start = SpotlightSelectionState(selection: selection, focusedPinID: nil)
        let next = start.afterPinTap("a", spotlight: Self.lit(["a", "b"]))
        #expect(next == SpotlightSelectionState(selection: selection, focusedPinID: "a"))
        #expect(next.afterPinTap("b", spotlight: Self.lit(["a", "b"]))
            == SpotlightSelectionState(selection: selection, focusedPinID: "b"))
    }

    @Test(arguments: [
        SpotlightSelection.area("10"), .river("Skagit"), .lake("Lake|1|2"),
    ])
    func aNonMemberPinInsideALitSelectionSwitchesTheSelectionToThatPin(_ selection: SpotlightSelection) {
        let start = SpotlightSelectionState(selection: selection, focusedPinID: "a")
        let next = start.afterPinTap("z", spotlight: Self.lit(["a", "b"]))
        #expect(next == SpotlightSelectionState(selection: .pin("z"), focusedPinID: nil))
    }

    @Test func aSelectionThatLitNothingCannotFocusAPin() {
        let start = SpotlightSelectionState(selection: Self.area, focusedPinID: nil)
        let next = start.afterPinTap("a", spotlight: nil)
        #expect(next == SpotlightSelectionState(selection: .pin("a"), focusedPinID: nil))
    }

    @Test func aPinTapWhileAPinIsSelectedSwitchesToTheNewPin() {
        let start = SpotlightSelectionState(selection: .pin("a"), focusedPinID: nil)
        let next = start.afterPinTap("b", spotlight: Self.lit(["a"]))
        #expect(next == SpotlightSelectionState(selection: .pin("b"), focusedPinID: nil))
        // Even if the same pin is reported again, nothing is focused on a pin selection.
        #expect(start.afterPinTap("a", spotlight: Self.lit(["a"])) == start)
    }

    // MARK: MapKit's own pin selection

    @Test(arguments: [
        SpotlightSelectionState(),
        SpotlightSelectionState(selection: .pin("a"), focusedPinID: nil),
        SpotlightSelectionState(selection: .area("10"), focusedPinID: "a"),
        SpotlightSelectionState(selection: .river("Skagit"), focusedPinID: nil),
    ])
    func aMapKitDeselectNeverChangesTheSelection(_ start: SpotlightSelectionState) {
        // The deselect MapKit sends for a tap on empty map is not a decision:
        // the tap router decides that tap, so a deselect must not close a pin
        // selection (a tap inside the lit circle does nothing) or unfocus a pin.
        #expect(start.afterMapKitPin(nil, spotlight: Self.lit(["a"])) == start)
        #expect(start.afterMapKitPin(nil, spotlight: nil) == start)
    }

    @Test func aMapKitPinSelectionGoesThroughThePinTapRules() {
        let start = SpotlightSelectionState(selection: Self.area, focusedPinID: nil)
        let spotlight = Self.lit(["a"])
        #expect(start.afterMapKitPin("a", spotlight: spotlight) == start.afterPinTap("a", spotlight: spotlight))
        #expect(start.afterMapKitPin("z", spotlight: spotlight) == start.afterPinTap("z", spotlight: spotlight))
    }

    // MARK: Map taps and the MapKit pin

    @Test func selectingFromTheMapClearsAnyFocusedPin() {
        let start = SpotlightSelectionState(selection: nil, focusedPinID: "a")
        #expect(start.afterSelect(.river("Skagit"))
            == SpotlightSelectionState(selection: .river("Skagit"), focusedPinID: nil))
    }

    @Test func dismissingClearsTheSelectionAndTheFocusedPin() {
        let start = SpotlightSelectionState(selection: Self.area, focusedPinID: "a")
        #expect(start.afterDismiss() == SpotlightSelectionState())
    }

    @Test func theMapPinIsTheSelectedPinOrTheFocusedOne() {
        #expect(SpotlightSelectionState().mapPinID == nil)
        #expect(SpotlightSelectionState(selection: .pin("a"), focusedPinID: nil).mapPinID == "a")
        #expect(SpotlightSelectionState(selection: Self.area, focusedPinID: "b").mapPinID == "b")
        #expect(SpotlightSelectionState(selection: Self.area, focusedPinID: nil).mapPinID == nil)
        #expect(SpotlightSelectionState(selection: .river("Skagit"), focusedPinID: nil).mapPinID == nil)
    }

    // MARK: The test seam

    @MainActor private static func loadedModel() throws -> FishingMapModel {
        let bundle = try #require(FixtureBundle.loader)
        let model = FishingMapModel()
        try model.loadFromBundle(bundle: bundle)
        // `load` adds the bundled piers under the seam; `loadFromBundle` alone does not.
        let url = try #require(bundle.url(forResource: "piers.sample", withExtension: "geojson"))
        model.piers = try WDFWLayerLoader.piers(from: Data(contentsOf: url))
        return model
    }

    /// A launch standing on a lake's own point and named for it, which is what
    /// `Lake.match` needs to index it. Only lakes that match themselves alone.
    @MainActor private static func addRamp(on lake: Lake, to model: FishingMapModel) -> AccessSite {
        let ramp = AccessSite(facilityName: lake.name, countyName: lake.county, hasLaunch: true,
                              launchSurface: .gravel, hasRestrooms: false, directions: "",
                              coordinate: lake.coordinate)
        model.accessSites.append(ramp)
        model.indexWaterbodies()
        return ramp
    }

    @MainActor private static func indexableLakes(_ model: FishingMapModel) -> [Lake] {
        model.lakes.filter {
            Lake.match(facilityName: $0.name, at: $0.coordinate, in: model.lakes)?.id == $0.id
        }
    }

    @Test @MainActor func areaAndRiverAndPinSeamsResolveAgainstTheLoadedData() throws {
        let model = try Self.loadedModel()
        let firstSite = try #require(model.accessSites.first).id
        let firstRiver = try #require(model.rivers.first).id

        #expect(model.seamSelection(.area("13")) == .init(selection: .area("13"), focusedPinID: nil))
        // No id: the same river the old `-uiTestingDetail river` picked.
        #expect(model.seamSelection(.river(nil)) == .init(selection: .river(firstRiver), focusedPinID: nil))
        #expect(model.seamSelection(.river(firstRiver)) == .init(selection: .river(firstRiver), focusedPinID: nil))
        #expect(model.seamSelection(.pin) == .init(selection: .pin(firstSite), focusedPinID: nil))
    }

    @Test @MainActor func anIdThatIsNotThereOpensNothing() throws {
        let model = try Self.loadedModel()
        #expect(model.seamSelection(.area("9")) == nil)
        #expect(model.seamSelection(.river("No Such River")) == nil)
        #expect(model.seamSelection(.lake("No Such Lake")) == nil)
        #expect(model.seamSelection(.pinInArea("9")) == nil)
    }

    @Test @MainActor func pinInAreaOpensTheAreaWithAMemberPinFocused() throws {
        let model = try Self.loadedModel()
        let chosen = try #require(model.seamSelection(.pinInArea("13")))
        #expect(chosen.selection == .area("13"))
        let focused = try #require(chosen.focusedPinID)
        let state = try #require(model.spotlight(for: .area("13")))
        #expect(state.isLit(siteID: focused))
    }

    @Test @MainActor func aLakeSeamWithNoIdPrefersALakeThatHasMemberSites() throws {
        let model = try Self.loadedModel()
        let candidates = Self.indexableLakes(model)
        let withRamp = try #require(candidates.last)
        let first = try #require(model.lakes.first)
        // The two-site fixture sits wholly inside a marine area, so no lake has
        // members until one gets a ramp; with none the seam falls back to the
        // first lake.
        #expect(model.seamSelection(.lake(nil)) == .init(selection: .lake(first.id), focusedPinID: nil))
        _ = Self.addRamp(on: withRamp, to: model)
        #expect(model.seamSelection(.lake(nil)) == .init(selection: .lake(withRamp.id), focusedPinID: nil))
        #expect(withRamp.id != first.id)
    }

    @Test @MainActor func theOldDetailSeamsStillPreselectWhatTheyDid() throws {
        let model = try Self.loadedModel()
        let firstSite = try #require(model.accessSites.first).id
        let firstPier = try #require(model.piers.first).id
        let firstRiver = try #require(model.rivers.first).id
        #expect(model.detailSelection(.site) == .init(selection: .pin(firstSite), focusedPinID: nil))
        #expect(model.detailSelection(.pier) == .init(selection: .pin(firstPier), focusedPinID: nil))
        #expect(model.detailSelection(.river) == .init(selection: .river(firstRiver), focusedPinID: nil))
    }

    @Test @MainActor func aLakeIsLitByTheLaunchesIndexedToIt() throws {
        let model = try Self.loadedModel()
        let lake = try #require(Self.indexableLakes(model).first)
        let ramp = Self.addRamp(on: lake, to: model)
        let sites = model.spotlightSites
        #expect(sites.first { $0.id == ramp.id }?.lakeID == lake.id)
        // A pier has no lake index; it is never a lake member.
        let pier = try #require(model.piers.first)
        #expect(sites.first { $0.id == pier.id }?.lakeID == nil)
        #expect(model.spotlight(for: .lake(lake.id))?.memberIDs == [ramp.id])
    }
}
