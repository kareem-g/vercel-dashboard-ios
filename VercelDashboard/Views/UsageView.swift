import SwiftUI

// Concept B · Midnight — Usage & Spend.
// Plan card with included-credit progress, spend-by-product rows with
// System Blue bars, billing period, and an Invoices section (new in
// v7): invoices are not returned by the public REST API, so the screen
// links out to the real Vercel billing page instead of inventing rows.

struct UsageView: View {
    @EnvironmentObject var state: AppState
    @StateObject private var vm = UsageViewModel()

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Usage & spend").font(.displayTitle(30)).foregroundStyle(Midnight.text)
                    StatusLabel(text: vm.usage?.plan ?? "—", dot: Midnight.green)
                }
                if let usage = vm.usage {
                    MidnightCard {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(alignment: .firstTextBaseline) {
                                Text("$\(String(format: "%.2f", usage.usedDollars))")
                                    .font(.appNumber(32)).foregroundStyle(Midnight.text)
                                Spacer()
                                Text("of $\(String(format: "%.2f", usage.includedDollars)) included")
                                    .font(.appBody(15)).foregroundStyle(Midnight.secondary)
                            }
                            ProgressView(value: usage.usedPercent)
                                .tint(Midnight.accent)
                                .scaleEffect(y: 2)
                            Text("\(Int(usage.usedPercent * 100))% of included credit used this cycle")
                                .font(.monoBody()).foregroundStyle(Midnight.secondary)
                            Text("\(usage.periodStart.formatted(date: .abbreviated, time: .omitted)) — \(usage.periodEnd.formatted(date: .abbreviated, time: .omitted))")
                                .font(.monoBody(11)).foregroundStyle(Midnight.tertiary)
                        }
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: "Spend by product")
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(usage.spendByProduct) { item in
                                MidnightCard {
                                    VStack(alignment: .leading, spacing: 6) {
                                        CaptionLabel(text: item.product)
                                        Text("$\(String(format: "%.2f", item.dollars))")
                                            .font(.appNumber(22)).foregroundStyle(Midnight.text)
                                        GeometryReader { geo in
                                            Capsule().fill(Midnight.accent)
                                                .frame(width: max(geo.size.width * CGFloat(item.cents) / CGFloat(maxSpend(usage)), 12), height: 5)
                                        }
                                        .frame(height: 5)
                                    }
                                }
                            }
                        }
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: "Invoices")
                        MidnightCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Invoices live on vercel.com").font(.appTitle(17)).foregroundStyle(Midnight.text)
                                Text("The public REST API does not list invoices. They are emailed to the team billing contact and shown on the billing page.")
                                    .font(.appBody(15)).foregroundStyle(Midnight.secondary)
                                if let url = URL(string: "https://vercel.com/account/billing") {
                                    Link("Open billing on vercel.com", destination: url)
                                        .font(.appBody(17)).foregroundStyle(Midnight.accent)
                                        .frame(minHeight: 44)
                                }
                            }
                        }
                    }
                } else {
                    ProgressView().tint(Midnight.accent)
                }
                if let error = vm.errorMessage {
                    Text(error).font(.appBody(15)).foregroundStyle(Midnight.orange)
                }
                if state.isDemoMode {
                    Text("Demo — sample usage figures, not your real Vercel bill.")
                        .font(.monoLabel(11)).foregroundStyle(Midnight.orange)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .background(Midnight.background)
        .navigationTitle("Usage")
        .navigationBarTitleDisplayMode(.large)
        .refreshable { await vm.load(state: state) }
        .task { await vm.load(state: state) }
    }

    private func maxSpend(_ usage: VercelUsage) -> Int {
        usage.spendByProduct.map(\.cents).max() ?? 1
    }
}
