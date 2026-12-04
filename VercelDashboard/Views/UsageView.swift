import SwiftUI

// Concept A · Usage & Spend — dashboard-style billing.
// Plan hero with a credit progress bar, spend by product with
// proportional bars, billing period, and an invoices note.

struct UsageView: View {
    @EnvironmentObject var state: AppState
    @StateObject private var vm = UsageViewModel()

    var body: some View {
        ZStack {
            ObsidianBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Usage & Spend").font(.serifTitle(30)).foregroundStyle(.white)
                        MonoStatusLabel(text: vm.usage?.plan ?? "—", dot: Glass.green)
                    }
                    if let usage = vm.usage {
                        GlassCard {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack(alignment: .firstTextBaseline) {
                                    Text("$\(String(format: "%.2f", usage.usedDollars))")
                                        .font(.serifTitle(32)).foregroundStyle(.white)
                                    Spacer()
                                    Text("of $\(String(format: "%.2f", usage.includedDollars)) included")
                                        .font(.system(size: 13)).foregroundStyle(Glass.muted)
                                }
                                ProgressView(value: usage.usedPercent)
                                    .tint(Glass.pink)
                                    .scaleEffect(y: 2)
                                Text("\(Int(usage.usedPercent * 100))% of included credit used this cycle")
                                    .font(.monoBody()).foregroundStyle(Glass.muted)
                                Text("\(usage.periodStart.formatted(date: .abbreviated, time: .omitted)) — \(usage.periodEnd.formatted(date: .abbreviated, time: .omitted))")
                                    .font(.monoBody(11)).foregroundStyle(Glass.faint)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        SectionHeader(title: "Spend by product")
                        ForEach(usage.spendByProduct) { item in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(item.product).font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                                    Spacer()
                                    Text("$\(String(format: "%.2f", item.dollars))").font(.monoBody()).foregroundStyle(Glass.muted)
                                }
                                GeometryReader { geo in
                                    Capsule().fill(Glass.pink.opacity(0.85))
                                        .frame(width: max(geo.size.width * CGFloat(item.cents) / CGFloat(maxSpend(usage)), 12), height: 5)
                                }
                                .frame(height: 5)
                            }
                            .padding(14)
                            .background(RoundedRectangle(cornerRadius: 16).fill(.white.opacity(0.06)))
                        }
                        GlassCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("INVOICES").font(.monoLabel(10)).tracking(2).foregroundStyle(Glass.muted)
                                Text("Invoices are listed in the Vercel dashboard and emailed to the team billing contact. In live mode this screen links out to the billing page for the selected team.")
                                    .font(.system(size: 14)).foregroundStyle(Glass.muted)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    } else {
                        ProgressView().tint(.white)
                    }
                    if let error = vm.errorMessage {
                        Text(error).font(.system(size: 13, weight: .semibold)).foregroundStyle(Glass.amber)
                    }
                    if state.isDemoMode {
                        Text("DEMO — sample usage figures, not your real Vercel bill.")
                            .font(.monoLabel(11)).foregroundStyle(Glass.amber)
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
