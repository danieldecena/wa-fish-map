import SwiftUI

/// A river's live flow and temperature against its own history. Observations
/// with timestamps, never a claim that the river is open.
struct RiverConditionsView: View {
    @ObserveInjection var redraw
    let river: River
    let stats: RiverFlowStats?
    let flow: RiverFlow?
    /// False when the USGS fetch failed, so a missing reading is not blamed on
    /// the gauge.
    var flowsLoaded = true
    let planDate: Date

    private var month: Int { PlanClock.month(for: planDate) }
    private var day: Int { PlanClock.day(for: planDate) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("\(river.kind.rawValue.capitalized) conditions").font(.headline)

            if let stats, let discharge = flow?.discharge {
                Text("\(Int(discharge.rounded())) cfs")
                    .font(.title2.weight(.semibold))
                    .accessibilityIdentifier("riverDischarge")
                if let summary = stats.summary(discharge: discharge, month: month, day: day) {
                    Text(summary).font(.subheadline)
                }
                // The sentence stays. The strip adds the one thing it cannot
                // carry: how far into a tail the reading is.
                if let row = stats.percentiles(month: month, day: day),
                   let position = RiverFlowStats.trackPosition(discharge: discharge,
                                                               percentiles: row) {
                    FlowRangeStrip(position: position, discharge: discharge)
                        .padding(.top, 2)
                }
                // Timestamps are per-series: a gauge can report flow every 15
                // minutes and temperature hourly, so one "as of" would date one
                // of them wrongly.
                if let at = flow?.dischargeAt {
                    Label(Self.stamp(at), systemImage: "clock")
                        .font(.caption).foregroundStyle(DS.Ink.fineprint)
                }
                if let tempC = flow?.waterTempC, let tempF = flow?.waterTempF {
                    Divider()
                    Text("\(tempF, specifier: "%.0f")°F water (\(tempC, specifier: "%.1f")°C)")
                        .font(.subheadline.weight(.medium))
                    if let at = flow?.waterTempAt {
                        Label(Self.stamp(at), systemImage: "clock")
                            .font(.caption).foregroundStyle(DS.Ink.fineprint)
                    }
                }
                Divider()
                Text("USGS gauge \(stats.gaugeName.capitalized), \(stats.yearsOfRecord) years of record")
                    .font(.caption2).foregroundStyle(DS.Ink.fineprint)
                Text("Compared against this river's own flow for the time of year, not against other rivers.")
                    .font(.caption2).foregroundStyle(DS.Ink.fineprint)
            } else if stats == nil {
                // Distinguishing these two matters: "no gauge exists" is
                // permanent, "no reading right now" is not.
                Text("No USGS gauge on this \(river.kind.rawValue), so there is nothing to report on its flow.")
                    .font(.subheadline).foregroundStyle(DS.Ink.fineprint)
            } else if !flowsLoaded {
                Text("Couldn't reach USGS for a live reading. Check your connection and reopen.")
                    .font(.subheadline).foregroundStyle(DS.Ink.fineprint)
                if let stats {
                    Text("USGS gauge \(stats.gaugeName.capitalized)")
                        .font(.caption2).foregroundStyle(DS.Ink.fineprint)
                }
            } else {
                Text("This river has a gauge, but it is not reporting right now.")
                    .font(.subheadline).foregroundStyle(DS.Ink.fineprint)
                if let stats {
                    Text("USGS gauge \(stats.gaugeName.capitalized)")
                        .font(.caption2).foregroundStyle(DS.Ink.fineprint)
                }
            }
        }
    }

    private static func stamp(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, h:mm a"
        return "Reading taken \(formatter.string(from: date))"
    }
}
