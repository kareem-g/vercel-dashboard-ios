import SwiftUI

// Concept B · Midnight — Alerts.
// Inset grouped list: needs-attention first, then shipped & promoted.
// Tap a row to mark it read. In live mode the list is built from the
// real deployments (failed → "Deploy failed", ready → "Deploy shipped").
// Push and Live Activities live on the Notifications screen (new in v7).

struct AlertsView: View {
    @EnvironmentObject var state: AppState

    private var unreadCount: Int { state.alerts.filter { !$0.isRead }.count }
    private var failedAlerts: [AlertItem] { state.alerts.filter { $0.kind == .failed } }
    private var shippedAlerts: [AlertItem] { state.alerts.filter { $0.kind != .failed } }

    var body: some View {
        List {
            Section {
                NavigationLink { NotificationsView() } label: {
                    HStack(spacing: 12) {
                        RowIcon(systemName: "bell.badge", color: Midnight.accent)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Notifications").font(.appBody(17)).foregroundStyle(Midnight.text)
                            Text("Push, Live Activities & test alert").font(.appBody(14)).foregroundStyle(Midnight.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold)).foregroundStyle(Midnight.tertiary)
                    }
                    .frame(minHeight: 56)
                }
                .listRowBackground(Midnight.card)
            }
            if state.alerts.isEmpty {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("No alerts yet.").font(.appTitle(17)).foregroundStyle(Midnight.text)
                        Text("When a deploy fails or ships, it will appear here.")
                            .font(.appBody(15)).foregroundStyle(Midnight.secondary)
                    }
                    .frame(minHeight: 56, alignment: .leading)
                    .listRowBackground(Midnight.card)
                }
            }
            if !failedAlerts.isEmpty {
                Section("Needs attention · \(failedAlerts.count)") {
                    ForEach(failedAlerts) { alert in alertRow(alert) }
                }
            }
            if !shippedAlerts.isEmpty {
                Section("Shipped & promoted · \(shippedAlerts.count)") {
                    ForEach(shippedAlerts) { alert in alertRow(alert) }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Midnight.background)
        .navigationTitle("Alerts")
        .navigationBarTitleDisplayMode(.large)
        .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 104) }
    }

    private func alertRow(_ alert: AlertItem) -> some View {
        Button { state.markAlertRead(alert) } label: {
            HStack(spacing: 12) {
                Image(systemName: alertIcon(for: alert.kind))
                    .foregroundStyle(alert.kind == .failed ? Midnight.red : Midnight.green)
                    .font(.system(size: 22))
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(alert.kind == .failed ? Midnight.redSoft : Midnight.greenSoft))
                VStack(alignment: .leading, spacing: 3) {
                    Text(alert.title).font(.appBody(17)).foregroundStyle(Midnight.text)
                    Text(alert.body).font(.appBody(14)).foregroundStyle(Midnight.secondary).lineLimit(2)
                    Text(alert.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.monoBody(11)).foregroundStyle(Midnight.tertiary)
                }
                Spacer()
                if !alert.isRead { Circle().fill(Midnight.orange).frame(width: 9, height: 9) }
            }
            .frame(minHeight: 56)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .listRowBackground(Midnight.card)
    }

    private func alertIcon(for kind: AlertItem.AlertKind) -> String {
        switch kind {
        case .failed: return "xmark.circle.fill"
        case .shipped: return "checkmark.circle.fill"
        case .promoted: return "arrow.up.circle.fill"
        case .domain: return "globe"
        case .info: return "bell.fill"
        }
    }
}
