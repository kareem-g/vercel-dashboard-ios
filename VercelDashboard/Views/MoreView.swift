import SwiftUI

// Concept A · More — the fifth tab. Analytics, Usage, Alerts, Settings
// and Connect live here as large glass menu rows, each opening as a sheet.

struct MoreView: View {
    @EnvironmentObject var state: AppState
    @State private var showAnalytics = false
    @State private var showUsage = false
    @State private var showAlerts = false
    @State private var showSettings = false
    @State private var showConnect = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Insights")
                menuRow(icon: "chart.line.uptrend.xyaxis", title: "Web Analytics", subtitle: "Visitors · Pages · Referrers · Devices") {
                    showAnalytics = true
                }
                menuRow(icon: "chart.bar", title: "Usage & Spend", subtitle: "Plan · Included credit · Spend by product") {
                    showUsage = true
                }
                SectionHeader(title: "Activity")
                menuRow(icon: "bell", title: "Alerts", subtitle: "\(state.alerts.filter { !$0.isRead }.count) unread · Deploy failures & ships", badge: state.alerts.contains { !$0.isRead }) {
                    showAlerts = true
                }
                SectionHeader(title: "Account")
                menuRow(icon: "key", title: "Connect token", subtitle: state.isConnected ? "Token saved in Keychain" : "Demo Mode — no token saved") {
                    showConnect = true
                }
                menuRow(icon: "gearshape", title: "Settings", subtitle: "Team · Face ID lock · About") {
                    showSettings = true
                }
                GlassCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("ABOUT THIS APP").font(.monoLabel(10)).tracking(2).foregroundStyle(Glass.muted)
                        Text("An independent Vercel client. Not affiliated with or endorsed by Vercel, Inc.")
                            .font(.system(size: 14)).foregroundStyle(Glass.muted)
                        Link("Vercel API docs", destination: URL(string: "https://vercel.com/docs/rest-api")!)
                            .font(.system(size: 14, weight: .semibold)).foregroundStyle(Glass.blue)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
        }
        .sheet(isPresented: $showAnalytics) { AnalyticsView() }
        .sheet(isPresented: $showUsage) { UsageView() }
        .sheet(isPresented: $showAlerts) { AlertsView() }
        .sheet(isPresented: $showSettings) { SettingsView() }
        .sheet(isPresented: $showConnect) { ConnectTokenView() }
    }

    private func menuRow(icon: String, title: String, subtitle: String, badge: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Glass.pink)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Glass.pinkSoft))
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.system(size: 17, weight: .semibold)).foregroundStyle(.white)
                    Text(subtitle).font(.system(size: 13)).foregroundStyle(Glass.muted).lineLimit(1)
                }
                Spacer()
                if badge { Circle().fill(Glass.pink).frame(width: 9, height: 9) }
                Image(systemName: "chevron.right").foregroundStyle(Glass.faint)
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Glass.card))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Glass.cardBorder, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}
