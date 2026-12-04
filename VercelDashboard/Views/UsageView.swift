import SwiftUI

// Concept C · Bento Ops — Usage & Spend.
// Board: "Small tiles with big numbers. Numbers are the hero." Plan tile
// with a credit progress bar, spend-by-product tiles with amber bars,
// billing period, and an invoices note.

struct UsageView: View {
    @EnvironmentObject var state: AppState
    @StateObject private var vm = UsageViewModel()

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ZStack {
            BentoBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Usage & spend").font(.bentoTitle(30)).foregroundStyle(Bento.text)
                        StatusLabel(text: vm.usage?.plan ?? "—", dot: Bento.success)
                    }
                    if let usage = vm.usage {
                        BentoTile(highlighted: true) {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack(alignment: .firstTextBaseline) {
                                    Text("$\(String(format: "%.2f", usage.usedDollars))")
                                        .font(.bentoNumber(32)).foregroundStyle(Bento.background)
                                    Spacer()
                                    Text("of $\(String(format: "%.2f", usage.includedDollars)) included")
                                        .font(.bentoBody(13)).foregroundStyle(Bento.background.opacity(0.75))
                                }
                                ProgressView(value: usage.usedPercent)
                                    .tint(Bento.background)
                                    .scaleEffect(y: 2)
                                Text("\(Int(usage.usedPercent * 100))% of included credit used this cycle")
                                    .font(.monoBody()).foregroundStyle(Bento.background.opacity(0.8))
                                Text("\(usage.periodStart.formatted(date: .abbreviated, time: .omitted)) — \(usage.periodEnd.formatted(date: .abbreviated, time: .omitted))")
                                    .font(.monoBody(11)).foregroundStyle(Bento.background.opacity(0.65))
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        SectionHeader(title: "Spend by product")
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(usage.spendByProduct) { item in
                                BentoTile {
                                    VStack(alignment: .leading, spacing: 6) {
                                        TileLabel(text: item.product)
                                        Text("$\(String(format: "%.2f", item.dollars))")
                                            .font(.bentoNumber(22)).foregroundStyle(Bento.text)
                                        GeometryReader { geo in
                                            Capsule().fill(Bento.amber.opacity(0.85))
                                                .frame(width: max(geo.size.width * CGFloat(item.cents) / CGFloat(maxSpend(usage)), 12), height: 5)
                                        }
                                        .frame(height: 5)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                        }
                        BentoTile {
                            VStack(alignment: .leading, spacing: 8) {
                                TileLabel(text: "Invoices")
                                Text("Invoices are listed in the Vercel dashboard and emailed to the team billing contact. In live mode this screen links out to the billing page for the selected team.")
                                    .font(.bentoBody(14)).foregroundStyle(Bento.muted)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    } else {
                        ProgressView().tint(Bento.amber)
                    }
                    if let error = vm.errorMessage {
                        Text(error).font(.bentoBody(13)).foregroundStyle(Bento.amber)
                    }
                    if state.isDemoMode {
                        Text("Demo — sample usage figures, not your real Vercel bill.")
                            .font(.monoLabel(11)).foregroundStyle(Bento.amber)
                    }
                }
                .padding(20)
            }
        }
        .refreshable { await vm.load(state: state) }
        .task { await vm.load(state: state) }
    }

    private func maxSpend(_ usage: VercelUsage) -> Int {
        usage.spendByProduct.map(\.cents).max() ?? 1
    }
}
