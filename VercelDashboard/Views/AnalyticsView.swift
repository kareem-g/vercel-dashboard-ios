import SwiftUI

// Concept C · Bento Ops — Web Analytics.
// Board: "Tile wall, tap-to-expand charts. Best analytics experience of
// the four." Range 7/30/90d, Visitors + Pageviews as big-number tiles,
// traffic trend tile (tap to expand), then ranked tiles with amber bars
// for Top pages, Top referrers and Devices.

struct AnalyticsView: View {
    @EnvironmentObject var state: AppState
    @StateObject private var vm = AnalyticsViewModel()
    @State private var expandedTile: String?

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ZStack {
            BentoBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Web analytics").font(.bentoTitle(30)).foregroundStyle(Bento.text)
                        StatusLabel(text: state.isDemoMode ? "Demo data · \(vm.range)" : "Live · \(vm.range)", dot: state.isDemoMode ? Bento.amber : Bento.success)
                    }
                    Picker("Range", selection: $vm.range) {
                        Text("7d").tag("7d"); Text("30d").tag("30d"); Text("90d").tag("90d")
                    }.pickerStyle(.segmented)
                    // Tile wall — tap a tile to expand it.
                    LazyVGrid(columns: columns, spacing: 12) {
                        statTile(id: "visitors", label: "Visitors", value: formatCount(vm.summary.visitors))
                        statTile(id: "pageviews", label: "Pageviews", value: formatCount(vm.summary.pageviews))
                    }
                    Button { withAnimation { expandedTile = expandedTile == "trend" ? nil : "trend" } } label: {
                        BentoTile {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    TileLabel(text: "Traffic trend")
                                    Spacer()
                                    Text(expandedTile == "trend" ? "Tap to shrink" : "Tap to expand").font(.bentoBody(12)).foregroundStyle(Bento.faint)
                                }
                                Sparkline(points: sparklinePoints(seed: "analytics-\(vm.range)", base: 80), color: Bento.amber)
                                    .frame(height: expandedTile == "trend" ? 140 : 56)
                                HStack {
                                    Text("Visitors").font(.monoBody(11)).foregroundStyle(Bento.muted)
                                    Spacer()
                                    Text(vm.range).font(.monoBody(11)).foregroundStyle(Bento.faint)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .buttonStyle(.plain)
                    analyticsList(title: "Top pages", rows: vm.summary.topPages)
                    analyticsList(title: "Top referrers", rows: vm.summary.topReferrers)
                    analyticsList(title: "Devices", rows: vm.summary.devices)
                    if state.isDemoMode {
                        BentoTile {
                            Text("Demo — sample analytics. Connect a token with Web Analytics enabled to see live numbers.")
                                .font(.bentoBody(13)).foregroundStyle(Bento.amber)
                        }
                    }
                }
                .padding(20)
            }
        }
        .task { await vm.load(state: state) }
    }

    private func statTile(id: String, label: String, value: String) -> some View {
        Button { withAnimation { expandedTile = expandedTile == id ? nil : id } } label: {
            BentoTile {
                VStack(alignment: .leading, spacing: 6) {
                    TileLabel(text: label)
                    Text(value).font(.bentoNumber(expandedTile == id ? 36 : 28)).foregroundStyle(Bento.text)
                    if expandedTile == id {
                        Sparkline(points: sparklinePoints(seed: "analytics-\(id)-\(vm.range)", base: 80), color: Bento.amber)
                            .frame(height: 48)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .buttonStyle(.plain)
    }

    private func analyticsList(title: String, rows: [AnalyticsRow]) -> some View {
        let maxValue = rows.map(\.value).max() ?? 1
        return VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: title)
            ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("\(index + 1).").font(.monoBody(12)).foregroundStyle(Bento.faint)
                        Text(row.label).font(.system(size: 15, design: .rounded)).foregroundStyle(Bento.text).lineLimit(1)
                        Spacer()
                        Text(formatCount(row.value)).font(.monoBody()).foregroundStyle(Bento.muted)
                    }
                    GeometryReader { geo in
                        Capsule().fill(Bento.amber.opacity(0.85))
                            .frame(width: max(geo.size.width * CGFloat(row.value) / CGFloat(maxValue), 12), height: 5)
                    }
                    .frame(height: 5)
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 14).fill(Bento.surface))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Bento.border, lineWidth: 1))
            }
        }
    }
}
