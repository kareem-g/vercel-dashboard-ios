import SwiftUI

// Concept A · Web Analytics — dashboard-style insights.
// Range 7/30/90d, hero Visitors + Pageviews with a sparkline, then ranked
// rows with proportional bars for Top pages, Top referrers and Devices.

struct AnalyticsView: View {
    @EnvironmentObject var state: AppState
    @StateObject private var vm = AnalyticsViewModel()

    var body: some View {
        ZStack {
            ObsidianBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Web Analytics").font(.serifTitle(30)).foregroundStyle(.white)
                        MonoStatusLabel(text: state.isDemoMode ? "Demo data · \(vm.range)" : "Live · \(vm.range)", dot: state.isDemoMode ? Glass.amber : Glass.green)
                    }
                    Picker("Range", selection: $vm.range) {
                        Text("7d").tag("7d"); Text("30d").tag("30d"); Text("90d").tag("90d")
                    }.pickerStyle(.segmented)
                    HStack(spacing: 12) {
                        statCard(label: "Visitors", value: formatCount(vm.summary.visitors))
                        statCard(label: "Pageviews", value: formatCount(vm.summary.pageviews))
                    }
                    GlassCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("TRAFFIC TREND").font(.monoLabel(10)).tracking(2).foregroundStyle(Glass.muted)
                            Sparkline(points: sparklinePoints(seed: "analytics-\(vm.range)", base: 80), color: .white)
                                .frame(height: 56)
                            HStack {
                                Text("Visitors").font(.monoBody(11)).foregroundStyle(Glass.muted)
                                Spacer()
                                Text(vm.range).font(.monoBody(11)).foregroundStyle(Glass.faint)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    analyticsList(title: "Top pages", rows: vm.summary.topPages)
                    analyticsList(title: "Top referrers", rows: vm.summary.topReferrers)
                    analyticsList(title: "Devices", rows: vm.summary.devices)
                    if state.isDemoMode {
                        GlassCard {
                            Text("DEMO — sample analytics. Connect a token with Web Analytics enabled to see live numbers.")
                                .font(.system(size: 13)).foregroundStyle(Glass.amber)
                        }
                    }
                }
                .padding(20)
            }
        }
        .task { await vm.load(state: state) }
    }

    private func statCard(label: String, value: String) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 6) {
                Text(label.uppercased()).font(.monoLabel(10)).tracking(2).foregroundStyle(Glass.muted)
                Text(value).font(.serifTitle(28)).foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func analyticsList(title: String, rows: [AnalyticsRow]) -> some View {
        let maxValue = rows.map(\.value).max() ?? 1
        return VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: title)
            ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("\(index + 1).").font(.monoBody(12)).foregroundStyle(Glass.faint)
                        Text(row.label).font(.system(size: 15)).foregroundStyle(.white).lineLimit(1)
                        Spacer()
                        Text(formatCount(row.value)).font(.monoBody()).foregroundStyle(Glass.muted)
                    }
                    GeometryReader { geo in
                        Capsule().fill(Glass.pink.opacity(0.85))
                            .frame(width: max(geo.size.width * CGFloat(row.value) / CGFloat(maxValue), 12), height: 5)
                    }
                    .frame(height: 5)
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 14).fill(.white.opacity(0.05)))
            }
        }
    }
}
