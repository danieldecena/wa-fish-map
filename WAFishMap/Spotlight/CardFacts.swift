import SwiftUI

/// Where a launch or pier is and what is there.
struct AccessFactsView: View {
    @ObserveInjection var redraw
    var site: AccessSite?
    var pier: FishingPier?
    let isMarine: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            pair {
                Label(isMarine ? "Marine water" : "Freshwater", systemImage: isMarine ? "water.waves" : "drop")
                if let site {
                    Label(site.hasLaunch ? "\(site.launchSurface.label) boat launch" : "Shore / bank access",
                          systemImage: site.hasLaunch ? "ferry" : "figure.fishing")
                }
            }
            if let site {
                pair {
                    Label(site.hasRestrooms ? "Restrooms on site" : "No restrooms",
                          systemImage: site.hasRestrooms ? "checkmark.circle" : "xmark.circle")
                        .foregroundStyle(site.hasRestrooms ? Color.primary : DS.Ink.fineprint)
                    if site.hasCamping { Label("Camping", systemImage: "tent") }
                }
                if site.ada.any { Label(adaSummary(site), systemImage: "figure.roll") }
                if !site.openDates.isEmpty { Label("Open: \(site.openDates)", systemImage: "calendar") }
                if !site.publicNotes.isEmpty {
                    Text(site.publicNotes).font(.caption).foregroundStyle(DS.Ink.fineprint)
                }
            }
            if let pier, !pier.websiteURL.isEmpty, let url = URL(string: pier.websiteURL) {
                Link(destination: url) { Label("Pier details (WDFW)", systemImage: "link") }
            }
        }
    }

    /// Two short facts on one line where they fit, so the Directions button
    /// under them stays in view.
    private func pair<Facts: View>(@ViewBuilder _ facts: () -> Facts) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 20, content: facts).fixedSize()
            VStack(alignment: .leading, spacing: 6, content: facts)
        }
    }

    private func adaSummary(_ site: AccessSite) -> String {
        var parts: [String] = []
        if site.ada.parking { parts.append("parking") }
        if site.ada.restroom { parts.append("restroom") }
        if site.ada.dock { parts.append("dock") }
        if site.ada.boatLaunch { parts.append("launch") }
        return "ADA access: " + parts.joined(separator: ", ")
    }
}
