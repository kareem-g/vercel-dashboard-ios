import SwiftUI

struct AlertsView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Alerts", trailing: "\(state.alerts.filter { !$0.isRead }.count) unread")
                if state.alerts.isEmpty {
                    GlassCard {
                        Text("No alerts yet. When a deploy fails or ships, it will appear here.")
                            .font(.system(size: 15)).foregroundStyle(Glass.muted)
                    }
                }
                ForEach(state.alerts) { alert in
                    Button { state.markAlertRead(alert) } label: {
                        HStack(spacing: 14) {
                            Image(systemName: alert.kind == .failed ? "xmark.circle.fill" : alert.kind == .shipped ? "checkmark.circle.fill" : "bell.fill")
                                .foregroundStyle(alert.kind == .failed ? Glass.red : Glass.green)
                                .font(.system(size: 22))
                            VStack(alignment: .leading, spacing: 4) {
                                Text(alert.title).font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                                Text(alert.body).font(.system(size: 13)).foregroundStyle(Glass.muted)
                                Text(alert.date.formatted(date: .abbreviated, time: .shortened)).font(.monoBody(size: 11)).foregroundStyle(Glass.faint)
                            }
                            Spacer()
                            if !alert.isRead { Circle().fill(Glass.pink).frame(width: 9, height: 9) }
                        }
                        .padding(16)
                        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(.white.opacity(alert.isRead ? 0.04 : 0.08)))
                        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Glass.cardBorder, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
                Text("Push notifications and Live Activities need a server / push provider and are not included in this client build — alerts are listed in-app. See README for how to add them.")
                    .font(.system(size: 13)).foregroundStyle(Glass.muted)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
        }
    }
}
