import SwiftUI
import Testing
import UIKit
@testable import WAFishMap

/// The lit shape is carried by its outline as well as by brightness, so the
/// white line has to read against the dimmed map, and the shield's accent
/// against the card.
struct SpotlightContrastTests {
    typealias Contrast = RatingBadgeContrastTests

    /// The largest flat colours of the map around Boston Harbor, sampled on the
    /// iOS 27 simulator with nothing selected (2026-12-22).
    static let basemap: [(name: String, dark: Bool, rgb: (Double, Double, Double))] = [
        ("light land", false, (247, 231, 208)), ("light water", false, (141, 220, 247)),
        ("dark land", true, (32, 94, 82)), ("dark water", true, (31, 54, 122)),
    ]

    private static func unit(_ rgb: (Double, Double, Double)) -> (Double, Double, Double) {
        (rgb.0 / 255, rgb.1 / 255, rgb.2 / 255)
    }

    @Test(arguments: [false, true])
    func theWhiteOutlineReadsOnTheDimmedMap(increasedContrast: Bool) {
        for ground in Self.basemap {
            let alpha = SpotlightStyle.dimAlpha(dark: ground.dark, increasedContrast: increasedContrast)
            let dimmed = Contrast.composite((0, 0, 0), alpha: Double(alpha), over: Self.unit(ground.rgb))
            let measured = Contrast.ratio((1, 1, 1), dimmed)
            #expect(measured >= 3, "White is \(String(format: "%.2f", measured)):1 on dimmed \(ground.name); needs 3:1.")
        }
    }

    /// The control: without the dim the same line is lost on light land.
    @Test func theOutlineWouldFailOnTheUndimmedLightMap() {
        #expect(Contrast.ratio((1, 1, 1), Self.unit(Self.basemap[0].rgb)) < 3)
    }

    @Test(arguments: [UIUserInterfaceStyle.light, .dark])
    func theShieldAccentReadsOnTheCard(style: UIUserInterfaceStyle) throws {
        let accent = Contrast.components(Color(uiColor: try #require(UIColor(named: "AccentColor"))), style)
        for surface in FineprintContrastTests.surfaces {
            let measured = Contrast.ratio(accent, Contrast.components(Color(uiColor: surface.color), style))
            #expect(measured >= 4.5,
                    "Accent is \(String(format: "%.2f", measured)):1 on \(surface.name); needs 4.5:1.")
        }
    }
}
