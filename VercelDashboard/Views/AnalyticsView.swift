import SwiftUI

struct AnalyticsView: View {
    @EnvironmentObject var state: AppState
    @StateObject private var vm = AnalyticsViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Web Analytics", trailing: vm.range)
                Picker("Range", selection: $vm.range) {
                    Text("7d").tag("7d"); Text("30d").tag("30d"); Text("90d").tag("90d")
                }.pickerStyle(.segmented)
                HStack(spacing: 12) {
                    statCard("Visitors", "\(vm.summary.visitors)")
                    statCard("Pageviews", "\(vm.summary.pageviews)")
                }
                analyticsList(title: "Top pages", rows: vm.summary.topPages)
                analyticsList(title: "Top referrers", rows: vm.summary.topReferrers)
                analyticsList(title: "Devices", rows: vm.summary.devices)
                if state.isDemoMode {
                    Text("DEMO — sample analytics. Connect a token with Web Analytics enabled to see live numbers.")
                        .font(.monoLabel(size: 11)).foregroundStyle(Glass.amber)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
        }
        .task { await vm.load(state: state) }
    }

    private func statCard(_ label: String, _ value: String) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 6) {
                Text(label.uppercased()).font(.monoLabel()).foregroundStyle(Glass.muted)
                Text(value).font(.serifTitle(28)).foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func analyticsList(title: String, rows: [AnalyticsRow]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: title)
            ForEach(rows) { row in
                HStack {
                    Text(row.label).font(.system(size: 15)).foregroundStyle(.white)
                    Spacer()
                    Text("\(row.value)").font(.monoBody()).foregroundStyle(Glass.muted)
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 14).fill(.white.opacity(0.05)))
            }
        }
    }
}
