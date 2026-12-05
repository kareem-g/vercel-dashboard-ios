import SwiftUI

// Concept B · Midnight — Web Analytics (board phone 03).
// Range 7/30/90d, Visitors + Pageviews hero cards, traffic bar chart,
// ranked grouped lists for Top pages, Top referrers and Devices with
// System Blue bars. The figures are Demo data: Web Analytics is a
// Vercel Pro feature whose numbers are not returned by the public REST
// API this client uses, so they are labelled DEMO and never passed off
// as live.

struct AnalyticsView: View {
    @EnvironmentObject var state: AppState
    @StateObject private var vm = AnalyticsViewModel()
    @State private var expandedTile: String?

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Web analytics").font(.displayTitle(30)).foregroundStyle(Midnight.text)
                    StatusLabel(text: "Demo data · \(vm.range)", dot: Midnight.orange)
                }
                Picker("Range", selection: $vm.range) {
                    Text("7d").tag("7d"); Text("30d").tag("30d"); Text("90d").tag("90d")
                }.pickerStyle(.segmented)
                LazyVGrid(columns: columns, spacing: 12) {
                    statCard(id: "visitors", label: "Visitors", value: formatCount(vm.summary.visitors))
                    statCard(id: "pageviews", label: "Pageviews", value: formatCount(vm.summary.pageviews))
                }
                Button { withAnimation { expandedTile = expandedTile == "trend" ? nil : "trend" } } label: {
                    MidnightCard {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                CaptionLabel(text: "Traffic trend")
                                Spacer()
                                Text(expandedTile == "trend" ? "Tap to shrink" : "Tap to expand").font(.appBody(13)).foregroundStyle(Midnight.tertiary)
                            }
                            BarChart(values: barChartValues(seed: "analytics-\(vm.range)"), color: Midnight.accent, highlightLast: true)
                                .frame(height: expandedTile == "trend" ? 140 : 56)
                            HStack {
                                Text("Visitors").font(.monoBody(11)).foregroundStyle(Midnight.secondary)
                                Spacer()
                                Text(vm.range).font(.monoBody(11)).foregroundStyle(Midnight.tertiary)
                            }
                        }
                    }
                }
                .buttonStyle(.plain)
                analyticsList(title: "Top pages", rows: vm.summary.topPages)
                analyticsList(title: "Top referrers", rows: vm.summary.topReferrers)
                analyticsList(title: "Devices", rows: vm.summary.devices)
                MidnightCard {
                    Text("Demo — sample analytics. Web Analytics numbers are not returned by the public Vercel REST API, so live figures need the Web Analytics dashboard on vercel.com.")
                        .font(.appBody(15)).foregroundStyle(Midnight.orange)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .background(Midnight.background)
        .navigationTitle("Analytics")
        .navigationBarTitleDisplayMode(.large)
        .task { await vm.load(state: state) }
    }

    private func statCard(id: String, label: String, value: String) -> some View {
        Button { withAnimation { expandedTile = expandedTile == id ? nil : id } } label: {
            MidnightCard {
                VStack(alignment: .leading, spacing: 6) {
                    CaptionLabel(text: label)
                    Text(value).font(.appNumber(expandedTile == id ? 36 : 28)).foregroundStyle(Midnight.text)
                    if expandedTile == id {
                        BarChart(values: barChartValues(seed: "analytics-\(id)-\(vm.range)"), color: Midnight.accent)
                            .frame(height: 48)
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func analyticsList(title: String, rows: [AnalyticsRow]) -> some View {
        let maxValue = rows.map(\.value).max() ?? 1
        return VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: title)
            MidnightCard {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("\(index + 1).").font(.monoBody(12)).foregroundStyle(Midnight.tertiary)
                                Text(row.label).font(.appBody(17)).foregroundStyle(Midnight.text).lineLimit(1)
                                Spacer()
                                Text(formatCount(row.value)).font(.monoBody()).foregroundStyle(Midnight.secondary)
                            }
                            GeometryReader { geo in
                                Capsule().fill(Midnight.accent)
                                    .frame(width: max(geo.size.width * CGFloat(row.value) / CGFloat(maxValue), 12), height: 5)
                            }
                            .frame(height: 5)
                        }
                    }
                }
            }
        }
    }
}
