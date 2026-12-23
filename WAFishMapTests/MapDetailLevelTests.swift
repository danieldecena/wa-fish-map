import Testing
@testable import WAFishMap

/// Guards the defect the launch screenshot showed: statewide, every access site
/// drew a pin and the badges piled into an unreadable mass of overlapping
/// "+N more" labels.
struct MapDetailLevelTests {
    @Test func pinsDrawWhenTheCameraIsCloseEnoughToReadThem() {
        #expect(MapDetailLevel.showsPins(atCameraDistance: 5_000))
        #expect(MapDetailLevel.showsPins(atCameraDistance: 399_999))
    }

    @Test func pinsHandOverToHeatOnceBadgesWouldOverlap() {
        #expect(!MapDetailLevel.showsPins(atCameraDistance: 400_000, heatEnabled: true))
        #expect(!MapDetailLevel.showsPins(atCameraDistance: 3_000_000, heatEnabled: true))
    }

    /// The camera starts at `greatestFiniteMagnitude` before the first camera
    /// event, so the very first frame must not be treated as a close-up.
    @Test func theInitialUnknownDistanceHidesPinsWhenHeatCoversIt() {
        #expect(!MapDetailLevel.showsPins(atCameraDistance: .greatestFiniteMagnitude, heatEnabled: true))
    }

    @Test func heatIsForcedOnWhereverPinsAreHidden() {
        #expect(MapDetailLevel.showsHeat(userEnabled: false, atCameraDistance: 400_000, enabled: true))
        #expect(MapDetailLevel.showsHeat(userEnabled: false, atCameraDistance: .greatestFiniteMagnitude, enabled: true))
    }

    /// The control: forcing heat on when zoomed out must not mean heat is always
    /// on, or the toggle is decorative and this predicate cannot fail.
    @Test func heatStaysOffWhenZoomedInAndTheUserHasNotAskedForIt() {
        #expect(!MapDetailLevel.showsHeat(userEnabled: false, atCameraDistance: 5_000, enabled: true))
    }

    @Test func theUserToggleStillWinsWhenZoomedIn() {
        #expect(MapDetailLevel.showsHeat(userEnabled: true, atCameraDistance: 5_000, enabled: true))
    }

    /// The switch is the app's shipped state: off hides heat at every distance,
    /// including the far view where it used to be forced on.
    @Test func heatIsHiddenAtEveryDistanceWhileTheSwitchIsOff() {
        #expect(!MapLayers.heatEnabled)
        for distance in [5_000, 399_999, 400_000, .greatestFiniteMagnitude] as [Double] {
            for userEnabled in [false, true] {
                #expect(!MapDetailLevel.showsHeat(userEnabled: userEnabled, atCameraDistance: distance))
                #expect(!MapDetailLevel.showsHeat(userEnabled: userEnabled, atCameraDistance: distance, enabled: false))
            }
        }
    }

    /// With heat hidden nothing replaces the pins, so they stay at every
    /// distance: the statewide opening view was drawing none.
    @Test func pinsShowAtEveryDistanceWhileHeatIsHidden() {
        for distance in [5_000, 399_999, 400_000, 3_000_000, .greatestFiniteMagnitude] as [Double] {
            #expect(MapDetailLevel.showsPins(atCameraDistance: distance))
        }
    }

    /// Pins or heat, always one of them, in the shipped state.
    @Test func theMapIsNeverBlank() {
        for distance in [5_000, 399_999, 400_000, 3_000_000, .greatestFiniteMagnitude] as [Double] {
            for userEnabled in [false, true] {
                #expect(MapDetailLevel.showsPins(atCameraDistance: distance)
                    || MapDetailLevel.showsHeat(userEnabled: userEnabled, atCameraDistance: distance))
            }
        }
    }
}
