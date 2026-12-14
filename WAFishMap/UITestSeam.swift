import Foundation

/// The launch arguments a UI test may set, and nothing else.
///
/// The verify badge was shipped "proven by tests and by reading the diff, not by
/// observation" because there was no way to assert anything on screen. Observing
/// it needs the app to be deterministic at launch: real WDFW data arrives in an
/// arbitrary order and the badge only renders for a species flagged in the month
/// being planned, so a test driving the live app would be asserting against a
/// moving target.
///
/// `-uiTesting` loads the bundled fixture instead of the network and preselects
/// the first site, so the detail sheet is up without synthesising a tap.
/// `-planMonth n` pins the month the ratings are computed for.
/// `-uiTestingDetail site|pier|river` picks which detail sheet opens instead of
/// the site sheet. Added so "every sheet carries the disclaimer and a WDFW link"
/// can be observed on all three sheets: tapping pins on a clustered map is the
/// moving target this seam exists to avoid.
///
/// `-uiTestingRegion lat,lon,span` pins the camera so a map frame is the
/// same frame every run.
///
/// `-planDaysAhead n` starts the plan n days from now, so the weather section's
/// "forecast doesn't reach that date" state can be put on screen on demand.
/// Added for App Review 5.2.5 (2026-09-24), which opened exactly that state.
///
/// `-uiTestingSelect area:9 | river | river:id | lake | lake:id | pin | pinInArea:9`
/// preselects a spotlight selection so a test starts with a card open instead
/// of synthesising a map tap. An id that is not there is the consumer's to
/// resolve; this file only reads the argument.
///
/// Deliberately not a general test harness: six arguments.
enum UITestSeam {
    static var isActive: Bool {
        ProcessInfo.processInfo.arguments.contains("-uiTesting")
    }

    /// Month 1–12 from `-planMonth n`, or `nil` when unset or out of range.
    /// An out-of-range value reads as unset rather than clamping, so a typo in a
    /// test fails on the assertion instead of quietly planning for a month the
    /// test did not ask for.
    static var planMonth: Int? {
        let args = ProcessInfo.processInfo.arguments
        guard let flag = args.firstIndex(of: "-planMonth"),
              let month = Int(args[safe: flag + 1] ?? ""),
              (1...12).contains(month)
        else { return nil }
        return month
    }

    /// The plan's starting date from `-planDaysAhead n`: now when unset, and also
    /// now when `n` is outside 1...365, the same unset rule as `planMonth`.
    static var initialPlanDate: Date {
        let args = ProcessInfo.processInfo.arguments
        guard let flag = args.firstIndex(of: "-planDaysAhead"),
              let days = Int(args[safe: flag + 1] ?? ""),
              (1...365).contains(days)
        else { return Date() }
        return Date().addingTimeInterval(Double(days) * 86_400)
    }

    enum Detail: String {
        case site, pier, river
    }

    enum Selection: Equatable {
        case area(String)
        case river(String?)
        case lake(String?)
        case pin
        case pinInArea(String)
    }

    /// The selection from `-uiTestingSelect`, or `nil` when unset or unrecognised.
    static var selection: Selection? {
        let args = ProcessInfo.processInfo.arguments
        guard let flag = args.firstIndex(of: "-uiTestingSelect") else { return nil }
        return parse(args[safe: flag + 1])
    }

    /// Pure so tests need no launch arguments. Anything unrecognised, a missing
    /// id where one is required, and an empty id all read as unset, the same
    /// typo rule as `planMonth`. An id is any non-empty text: whether it names a
    /// real area, river or lake is for the selection model, which already
    /// returns nil for an unknown one.
    static func parse(_ raw: String?) -> Selection? {
        guard let raw else { return nil }
        let parts = raw.split(separator: ":", maxSplits: 1, omittingEmptySubsequences: false)
        let id = parts.count == 2 ? String(parts[1]) : nil
        if let id, id.isEmpty { return nil }
        switch (parts.first.map(String.init), id) {
        case ("area", let id?): return .area(id)
        case ("river", _): return .river(id)
        case ("lake", _): return .lake(id)
        case ("pin", nil): return .pin
        case ("pinInArea", let id?): return .pinInArea(id)
        default: return nil
        }
    }

    /// A pinned camera from `-uiTestingRegion lat,lon,span`, or `nil`.
    ///
    /// The fourth argument, and it earned its place the same way the other
    /// three did. The regional map frames itself from the first location fix,
    /// so two screenshot runs twenty minutes apart produced different regions
    /// and different zooms and could not be compared. A gate that reads "the
    /// ratings separate at arm's length" cannot run on a frame that is a
    /// different frame every time.
    ///
    /// Returned as plain numbers so this file stays Foundation-only. Out of
    /// range reads as unset, the same rule as `planMonth`: a typo must not
    /// quietly frame somewhere the caller did not ask for.
    static var region: (latitude: Double, longitude: Double, span: Double)? {
        let args = ProcessInfo.processInfo.arguments
        guard let flag = args.firstIndex(of: "-uiTestingRegion"),
              let raw = args[safe: flag + 1] else { return nil }
        let parts = raw.split(separator: ",").compactMap { Double($0) }
        guard parts.count == 3,
              (-90...90).contains(parts[0]), (-180...180).contains(parts[1]),
              parts[2] > 0, parts[2] <= 90
        else { return nil }
        return (parts[0], parts[1], parts[2])
    }

    /// The sheet from `-uiTestingDetail`, or `nil` when unset or unrecognised,
    /// which reads as the site sheet. Same rule as `planMonth`: a typo is not
    /// quietly mapped to a sheet the test did not ask for.
    static var detail: Detail? {
        let args = ProcessInfo.processInfo.arguments
        guard let flag = args.firstIndex(of: "-uiTestingDetail") else { return nil }
        return args[safe: flag + 1].flatMap(Detail.init(rawValue:))
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
