import SwiftUI

// Concept C · Bento Ops — More, the fifth tab.
// Board: "Tile launcher grid. Same bento language." Analytics, Usage,
// Alerts, Settings and Connect as a 2-column tile launcher grid.

struct MoreView: View {
    @EnvironmentObject var state: AppState
    @State private var showAnalytics = false
    @State private var showUsage = false
    @State private var showAlerts = false
    @State private var showSettings = false
    @State private var showConnect = false

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Insights")
                LazyVGrid(columns: columns, spacing: 12) {
                    launcherTile(icon: "chart.line.uptrend.xyaxis", title: "Web analytics", subtitle: "Visitors · Pages · Referrers", color: Bento.amber) {
                        showAnalytics = true
                    }
                    launcherTile(icon: "chart.bar", title: "Usage & spend", subtitle: "Plan · Credit · Products", color: Bento.peach) {
                        showUsage = true
                    }
                }
                SectionHeader(title: "Activity")
                LazyVGrid(columns: columns, spacing: 12) {
                    launcherTile(icon: "bell", title: "Alerts", subtitle: "\(state.alerts.filter { !$0.isRead }.count) unread", color: Bento.amber, badge: state.alerts.contains { !$0.isRead }) {
                        showAlerts = true
                    }
                    launcherTile(icon: "key", title: "Connect token", subtitle: state.isConnected ? "Token in Keychain" : "Demo mode", color: Bento.success) {
                        showConnect = true
                    }
                    launcherTile(icon: "gearshape", title: "Settings", subtitle: "Team · Face ID · About", color: Bento.muted) {
                        showSettings = true
                    }
                }
                BentoTile {
                    VStack(alignment: .leading, spacing: 8) {
                        TileLabel(text: "About this app")
                        Text("An independent Vercel client. Not affiliated with or endorsed by Vercel, Inc.")
                            .font(.bentoBody(14)).foregroundStyle(Bento.muted)
                        Link("Vercel API docs", destination: URL(string: "https://vercel.com/docs/rest-api")!)
                            .font(.system(size: 14, weight: .semibold, design: .rounded)).foregroundStyle(Bento.link)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 20)
        }
        .sheet(isPresented: $showAnalytics) { AnalyticsView() }
        .sheet(isPresented: $showUsage) { UsageView() }
        .sheet(isPresented: $showAlerts) { AlertsView() }
        .sheet(isPresented: $showSettings) { SettingsView() }
        .sheet(isPresented: $showConnect) { ConnectTokenView() }
    }

    private func launcherTile(icon: String, title: String, subtitle: String, color: Color, badge: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            BentoTile {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Image(systemName: icon)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(color)
                            .frame(width: 44, height: 44)
                            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(color.opacity(0.14)))
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.white.opacity(0.10), lineWidth: 1).allowsHitTesting(false))
                        Spacer()
                        if badge { Circle().fill(Bento.amber).frame(width: 9, height: 9) }
                    }
                    Text(title).font(.system(size: 16, weight: .bold, design: .rounded)).foregroundStyle(Bento.text)
                    Text(subtitle).font(.bentoBody(12)).foregroundStyle(Bento.muted).lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .buttonStyle(.plain)
    }
}
