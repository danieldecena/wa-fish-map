import SwiftUI

/// The docked card that replaces the detail sheets: a header, the section names,
/// one page at a time and a pager. Every card ends on Rules and sources, and the
/// shield button reaches it from any page.
struct SelectionCard: View {
    @ObserveInjection var redraw
    static let maxWidth: CGFloat = 400

    let data: CardData
    let guide: FisheryGuide?
    let planDate: Date
    let stats: RiverFlowStats?
    let flow: RiverFlow?
    let flowsLoaded: Bool
    /// The area, river or lake a tapped site sits in; nil on its own card.
    var backTitle: String? = nil
    var onBack: () -> Void = {}
    let onClose: () -> Void
    /// The card's height on every page, so turning one never moves the arrows.
    var height: CGFloat? = nil

    @Environment(\.dynamicTypeSize) private var textSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    @State private var forward = true

    private var month: Int { PlanClock.month(for: planDate) }
    /// At accessibility sizes the card takes the width, and the name scrolls
    /// with the page so the buttons cannot squeeze it to nothing.
    private var isLargeText: Bool { textSize.isAccessibilitySize }

    private var pages: [CardPage] {
        CardPage.pages(species: data.species.map(\.species),
                       rowsPerPage: isLargeText ? 2 : 3,
                       extras: data.extras)
    }

    var body: some View {
        let pages = pages
        // Data can change under an open card, so the index is clamped, not trusted.
        let current = min(index, pages.count - 1)
        VStack(alignment: .leading, spacing: 6) {
            header(last: pages.count - 1, compact: pages[current] == .rules)
            sectionRow(pages, current: current)
            // Scrolls only when one page is taller than the card may be, as at
            // the largest text sizes: nothing is ever clipped.
            ViewThatFits(in: .vertical) {
                page(pages[current])
                // The flash is the cue that there is more below.
                ScrollView { page(pages[current]) }
                    .scrollIndicatorsFlash(onAppear: true)
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .id(current)
            .transition(reduceMotion ? .opacity : .push(from: forward ? .trailing : .leading))
            .clipped()
            if pages.count > 1 { pager(pages, current: current) }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .frame(maxWidth: isLargeText ? .infinity : Self.maxWidth)
        .frame(height: height)
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 24).onEnded { drag in
            guard abs(drag.translation.width) > abs(drag.translation.height) else { return }
            turn(drag.translation.width < 0 ? 1 : -1, from: current, count: pages.count)
        })
        .tint(DS.Ink.link)
        .modifier(GlassCard(fill: DS.Surface.card))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("selectionCard")
    }

    private func go(to target: Int, from current: Int) {
        forward = target > current
        withAnimation(.easeOut(duration: 0.2)) { index = target }
    }

    /// The arrows wrap.
    private func turn(_ step: Int, from current: Int, count: Int) {
        forward = step > 0
        withAnimation(.easeOut(duration: 0.2)) { index = (current + step + count) % count }
    }

    /// `compact` drops the subtitle, so the rules text fits without scrolling.
    private func header(last: Int, compact: Bool) -> some View {
        HStack(alignment: .top, spacing: 0) {
            if let backTitle {
                iconButton("chevron.backward", label: "Back to \(backTitle)", id: "cardBackButton", action: onBack)
            }
            if isLargeText {
                Spacer(minLength: 0)
            } else {
                name(compact: compact)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
            iconButton("exclamationmark.shield", label: "WDFW rules and guidance", id: "wdfwShieldButton") {
                go(to: last, from: min(index, last))
            }
            .foregroundStyle(.tint)
            iconButton("xmark", label: "Close", id: "closeCardButton", action: onClose)
        }
        // The buttons' own empty edges sit in the card's padding, so a name
        // keeps its width beside three of them.
        .padding(.trailing, -8)
        .padding(.leading, backTitle == nil ? 0 : -8)
    }

    /// Never cut short: a place is told apart by the end of its name.
    private func name(compact: Bool) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            // For a spot tapped inside an area the header is the way back; the
            // label beside the pin already carries the spot's name.
            Text(backTitle ?? data.title).font(.headline).fixedSize(horizontal: false, vertical: true)
            if !compact {
                Text(backTitle == nil ? data.subtitle : data.title).font(.caption).foregroundStyle(DS.Ink.fineprint)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// A badge beside its name, or above it where the two cannot share a line.
    private func badged<Name: View>(_ rating: FishingRating?, @ViewBuilder name: () -> Name) -> some View {
        let layout = isLargeText
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout())
        return layout {
            RatingBadge(rating: rating)
            name().fixedSize(horizontal: false, vertical: true)
        }
    }

    private func iconButton(_ symbol: String, label: String, id: String,
                            action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                // An icon past this size runs into its neighbour.
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .frame(width: 44, height: 44).contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(label)
        .accessibilityIdentifier(id)
    }

    /// A tap jumps to the section's first page; Rules opens on the rules text.
    private func sectionRow(_ pages: [CardPage], current: Int) -> some View {
        HStack(spacing: 16) {
            ForEach(CardSection.allCases, id: \.self) { section in
                if let first = section == .rules
                    ? pages.count - 1 : pages.firstIndex(where: { $0.section == section }) {
                    let isCurrent = pages[current].section == section
                    Button { go(to: first, from: current) } label: {
                        Text(section.rawValue)
                            .font(.subheadline.weight(isCurrent ? .semibold : .regular))
                            // Past this size the four names do not share a line.
                            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                            .foregroundStyle(isCurrent ? AnyShapeStyle(.primary) : AnyShapeStyle(.tint))
                            .overlay(alignment: .bottom) {
                                if isCurrent { Capsule().frame(height: 2).offset(y: 5) }
                            }
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.borderless)
                    .accessibilityAddTraits(isCurrent ? .isSelected : [])
                    .accessibilityIdentifier("cardSection\(section.rawValue)")
                }
            }
        }
    }

    /// The dots count the current section's pages; VoiceOver hears the whole card's.
    private func pager(_ pages: [CardPage], current: Int) -> some View {
        let count = pages.count
        let inSection = pages.indices.filter { pages[$0].section == pages[current].section }
        return HStack {
            iconButton("chevron.left", label: "Previous page", id: "cardPreviousButton") {
                turn(-1, from: current, count: count)
            }
            Spacer()
            Group {
                if inSection.count <= 9 {
                    HStack(spacing: 6) {
                        ForEach(inSection, id: \.self) { dot in
                            Circle()
                                // `.primary` turns fainter than the rest on the card's glass.
                                .fill(dot == current ? DS.Ink.link : DS.Ink.pageDot)
                                // One dot counts nothing; it stays for the spoken label.
                                .opacity(inSection.count > 1 ? 1 : 0)
                                .frame(width: dot == current ? 8 : 6, height: dot == current ? 8 : 6)
                        }
                    }
                } else {
                    Text("\(current - inSection[0] + 1) of \(inSection.count)")
                        .font(.caption).foregroundStyle(DS.Ink.fineprint)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Page \(current + 1) of \(count)")
            .accessibilityIdentifier("cardPageLabel")
            .accessibilityAdjustableAction { direction in
                turn(direction == .increment ? 1 : -1, from: current, count: count)
            }
            Spacer()
            iconButton("chevron.right", label: "Next page", id: "cardNextButton") {
                turn(1, from: current, count: count)
            }
        }
    }

    private func page(_ page: CardPage) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            if isLargeText { name(compact: page == .rules) }
            content(page)
        }
        .font(.subheadline)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private func content(_ page: CardPage) -> some View {
        switch page {
        case .glance(let names, let isFirst):
            glance(names, isFirst: isFirst)
        case .species(let name):
            if let season = data.species.first(where: { $0.species == name }) {
                speciesPage(season)
            }
        case .protectedArea:
            ProtectedAreaSection(check: data.protectedArea)
        case .flow:
            if let river = data.river {
                RiverConditionsView(river: river, stats: stats, flow: flow,
                                    flowsLoaded: flowsLoaded, planDate: planDate)
            }
        case .access:
            AccessFactsView(site: data.site, pier: data.pier, isMarine: data.isMarine)
            if let name = data.directionsName, let coordinate = data.coordinate {
                DirectionsButton(name: name, coordinate: coordinate)
                    .accessibilityIdentifier("directionsButton")
            }
            // Under the button: WDFW's directions can run long, and the button
            // must stay in view.
            if let words = data.site?.directions, !words.isEmpty {
                Text(words).font(.caption).foregroundStyle(DS.Ink.fineprint)
                    .accessibilityIdentifier("writtenDirections")
            }
        case .lakeFacts:
            if let lake = data.lake { LakeFactsSection(lake: lake) }
        case .tides:
            if let coordinate = data.coordinate {
                TidePredictionsView(coordinate: coordinate, planDate: planDate, isMarine: data.isMarine)
            }
        case .buoy:
            if let coordinate = data.coordinate {
                BuoyConditionsView(coordinate: coordinate, isMarine: data.isMarine)
            }
        case .weather:
            // Weather first: its Apple mark has to stay in view (5.2.5).
            if let coordinate = data.coordinate {
                PlanWeatherView(coordinate: coordinate, planDate: planDate)
                DaylightView(coordinate: coordinate, planDate: planDate).padding(.top, 4)
            }
        case .rules:
            rules
        }
    }

    @ViewBuilder private func glance(_ names: [String], isFirst: Bool) -> some View {
        if isFirst {
            // Read before the guidance it qualifies.
            if case .inside(let mpa) = data.protectedArea {
                Label(mpa.headline, systemImage: "exclamationmark.shield")
                    .font(.caption.weight(.semibold))
            } else if case .unavailable = data.protectedArea, data.site != nil || data.pier != nil {
                Label("Protected-area check unavailable", systemImage: "questionmark.circle")
                    .font(.caption.weight(.semibold))
            }
            if data.isClosed {
                ClosedBadge()
                Text("WDFW lists this pier as closed. Check the WDFW page before you go.")
                    .font(.caption)
            }
            // Words, not a rating badge: flow says nothing about the fishing.
            if let flow = data.flowNote { Text(flow) }
        }
        if !names.isEmpty {
            Text("What's biting").font(.headline)
                .accessibilityIdentifier("whatsBitingHeading")
            if isFirst, let note = data.ratingNote {
                Text(note).font(.caption).foregroundStyle(DS.Ink.fineprint)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("ratingNote")
            }
            ForEach(names, id: \.self) { name in
                if let season = data.species.first(where: { $0.species == name }) {
                    badged(season.rating(inMonth: month)) {
                        Text(season.species).accessibilityIdentifier("speciesName")
                    }
                    // A badge sits above its name here, so the gap over it has to
                    // be clearly wider than the one under it.
                    .padding(.top, isLargeText ? 12 : 0)
                    if season.riskMonths.contains(month) { verifyLabel }
                }
            }
        } else if !data.emptyMessage.isEmpty {
            Text(data.emptyMessage).foregroundStyle(DS.Ink.fineprint)
        }
        if data.hiddenSpeciesCount > 0 {
            Text("\(data.hiddenSpeciesCount) more not in season this month")
                .font(.caption).foregroundStyle(DS.Ink.fineprint)
        }
    }

    private var verifyLabel: some View {
        Label("Season varies — verify", systemImage: "exclamationmark.triangle")
            .font(.caption2)
            .foregroundStyle(DS.Ink.fineprint)
            .accessibilityIdentifier("verifyBadge")
    }

    /// The note line is left off the card (spec decision 7).
    @ViewBuilder private func speciesPage(_ season: SpeciesSeason) -> some View {
        badged(season.rating(inMonth: month)) {
            Text(season.species).font(.subheadline.weight(.semibold))
        }
        if let size = SpeciesSize.typical(for: season.species) {
            Text("Typical size \(size.range)").font(.caption).foregroundStyle(DS.Ink.fineprint)
        }
        if season.riskMonths.contains(month) {
            verifyLabel
            if let why = season.riskReason {
                Text(why).font(.caption2).foregroundStyle(DS.Ink.fineprint)
            }
        }
        SeasonRibbon(season: season, month: month, showsInitials: true)
        if let bestTime = season.bestTime {
            Label("Best time: \(bestTime)", systemImage: "clock")
                .font(.caption).foregroundStyle(DS.Ink.fineprint)
        }
        if let bait = season.bait {
            Label(bait, systemImage: "fish").font(.caption).foregroundStyle(DS.Ink.fineprint)
        }
    }

    @ViewBuilder private var rules: some View {
        if let urlString = guide?.wdfwURL, let url = URL(string: urlString) {
            Link(destination: url) {
                Label("Verify seasons & limits at WDFW", systemImage: "exclamationmark.shield")
                    .font(.subheadline.weight(.semibold))
            }
            .accessibilityIdentifier("wdfwLink")
        }
        if let disclaimer = guide?.disclaimer {
            Text(disclaimer).font(.caption).foregroundStyle(DS.Ink.fineprint)
                .accessibilityIdentifier("guidanceDisclaimer")
        }
        Text(["Not for navigation or safety decisions.", guide.map { "Guide from \($0.updated)." }]
            .compactMap { $0 }.joined(separator: " "))
            .font(.caption2).foregroundStyle(DS.Ink.fineprint)
        RatingLegend()
    }
}
