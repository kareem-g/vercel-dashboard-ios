import SwiftUI

// Concept B · Midnight — More, the fifth tab.
// Inset grouped list launcher (board: the More tab exists; its page
// was never drawn, so it is specified here in Midnight language):
// Insights (Analytics, Usage, Builds), Activity (Alerts, Notifications,
// Widgets), App (Settings, Connect token). Nothing hides a feature —
// every page is one tap away.

struct MoreView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        List {
            Section("Insights") {
                moreRow(icon: "chart.line.uptrend.xyaxis", title: "Web analytics", subtitle: "Visitors · Pages · Referrers", color: Midnight.accent) {
                    AnalyticsView()
                }
                moreRow(icon: "chart.bar", title: "Usage & spend", subtitle: "Plan · Credit · Products", color: Midnight.teal) {
                    UsageView()
                }
                moreRow(icon: "hammer", title: "Builds", subtitle: "CI runs · Retry failed builds", color: Midnight.orange) {
                    CIRunsView()
                }
            }
            Section("Activity") {
                moreRow(icon: "bell", title: "Alerts", subtitle: "\(state.alerts.filter { !$0.isRead }.count) unread", color: Midnight.orange, badge: state.alerts.contains { !$0.isRead }) {
                    AlertsView()
                }
                moreRow(icon: "bell.badge", title: "Notifications", subtitle: "Push · Live Activities · Test", color: Midnight.accent) {
                    NotificationsView()
                }
                moreRow(icon: "square.grid.2x2", title: "Widgets", subtitle: "Home-screen widget previews", color: Midnight.green) {
                    WidgetsView()
                }
            }
            Section("App") {
                moreRow(icon: "gearshape", title: "Settings", subtitle: "Team · Face ID · About", color: Midnight.secondary) {
                    SettingsView()
                }
                moreRow(icon: "key", title: "Connect token", subtitle: state.isConnected ? "Token in Keychain" : "Demo mode", color: Midnight.green) {
                    ConnectTokenView()
                }
            }
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("About this app").font(.appTitle(17)).foregroundStyle(Midnight.text)
                    Text("An independent Vercel client. Not affiliated with or endorsed by Vercel, Inc.")
                        .font(.appBody(15)).foregroundStyle(Midnight.secondary)
                    Link("Vercel API docs", destination: URL(string: "https://vercel.com/docs/rest-api")!)
                        .font(.appBody(17)).foregroundStyle(Midnight.accent)
                        .frame(minHeight: 44)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .listRowBackground(Midnight.card)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Midnight.background)
        .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 104) }
    }

    private func moreRow<Destination: View>(icon: String, title: String, subtitle: String, color: Color, badge: Bool = false, @ViewBuilder destination: () -> Destination) -> some View {
        NavigationLink(destination: destination) {
            HStack(spacing: 12) {
                RowIcon(systemName: icon, color: color)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.appBody(17)).foregroundStyle(Midnight.text)
                    Text(subtitle).font(.appBody(14)).foregroundStyle(Midnight.secondary)
                }
                Spacer()
                if badge { Circle().fill(Midnight.orange).frame(width: 9, height: 9) }
            }
            .frame(minHeight: 56)
        }
        .listRowBackground(Midnight.card)
    }
}
