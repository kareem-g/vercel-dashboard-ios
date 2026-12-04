import SwiftUI

struct UsageView: View {
    @EnvironmentObject var state: AppState
    @StateObject private var vm = UsageViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Usage & Spend", trailing: vm.usage?.plan ?? "—")
                if let usage = vm.usage {
                    GlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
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
                        }
                    }
                    SectionHeader(title: "Spend by product")
                    ForEach(usage.spendByProduct) { item in
                        HStack {
                            Text(item.product).font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                            Spacer()
                            Text("$\(String(format: "%.2f", item.dollars))").font(.monoBody()).foregroundStyle(Glass.muted)
                        }
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 16).fill(.white.opacity(0.06)))
                    }
                    GlassCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Invoices").font(.monoLabel()).foregroundStyle(Glass.muted)
                            Text("Invoices are listed in the Vercel dashboard and emailed to the team billing contact. In live mode this screen links out to the billing page for the selected team.")
                                .font(.system(size: 14)).foregroundStyle(Glass.muted)
                        }
                    }
                } else {
                    ProgressView().tint(.white)
                }
                if let error = vm.errorMessage {
                    Text(error).font(.system(size: 13, weight: .semibold)).foregroundStyle(Glass.amber)
                }
                if state.isDemoMode {
                    Text("DEMO — sample usage figures, not your real Vercel bill.").font(.monoLabel(size: 11)).foregroundStyle(Glass.amber)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
        }
        .refreshable { await vm.load(state: state) }
        .task { await vm.load(state: state) }
    }
}
