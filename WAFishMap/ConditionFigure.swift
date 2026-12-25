import SwiftUI

/// One reading: a symbol and its name over the figure. Several share a row, or
/// stack where the text is too large for one.
struct ConditionFigure: Identifiable {
    let label: String
    let symbol: String
    let value: String
    var id: String { label }
}

struct ConditionFigures: View {
    @ObserveInjection var redraw
    let figures: [ConditionFigure]

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 12) {
                ForEach(figures) { figure in
                    VStack(alignment: .leading, spacing: 2) {
                        name(figure)
                        value(figure)
                    }
                    .fixedSize()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                }
            }
            VStack(alignment: .leading, spacing: 6) {
                ForEach(figures) { figure in
                    HStack {
                        name(figure)
                        Spacer()
                        value(figure)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private func name(_ figure: ConditionFigure) -> some View {
        Label(figure.label, systemImage: figure.symbol)
            .font(.caption).foregroundStyle(DS.Ink.fineprint)
    }

    private func value(_ figure: ConditionFigure) -> some View {
        Text(figure.value).font(.subheadline.weight(.semibold).monospacedDigit())
    }
}
