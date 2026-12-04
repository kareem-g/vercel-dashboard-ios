import SwiftUI

// Concept C · Bento Ops — Alerts.
// Board: "Tile groups with icons." Unread count, kind icons (warm red
// for failures, success green for ships), tap a tile to mark read, and
// the honest note that push / Live Activities need a server.

struct AlertsView: View {
    @EnvironmentObject var state: AppState

    private var unreadCount: Int { state.alerts.filter { !$0.isRead }.count }
    private var failedAlerts: [AlertItem] { state.alerts.filter { $0.kind == .failed } }
    private var shippedAlerts: [AlertItem] { state.alerts.filter { $0.kind != .failed } }

    var body: some View {
        ZStack {
            BentoBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Alerts").font(.bentoTitle(30)).foregroundStyle(Bento.text)
                        StatusLabel(text: unreadCount > 0 ? "\(unreadCount) unread" : "All caught up", dot: unreadCount > 0 ? Bento.amber : Bento.success)
                    }
                    if state.alerts.isEmpty {
                        BentoTile {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("No alerts yet.").font(.system(size: 16, weight: .semibold, design: .rounded)).foregroundStyle(Bento.text)
                                Text("When a deploy fails or ships, it will appear here.")
                                    .font(.bentoBody(14)).foregroundStyle(Bento.muted)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    if !failedAlerts.isEmpty {
                        SectionHeader(title: "Needs attention", trailing: "\(failedAlerts.count)")
                        ForEach(failedAlerts) { alert in alertTile(alert) }
                    }
                    if !shippedAlerts.isEmpty {
                        SectionHeader(title: "Shipped & promoted", trailing: "\(shippedAlerts.count)")
                        ForEach(shippedAlerts) { alert in alertTile(alert) }
                    }
                    BentoTile {
                        Text("Push notifications and Live Activities need a server / push provider and are not included in this client build — alerts are listed in-app. See README for how to add them.")
                            .font(.bentoBody(13)).foregroundStyle(Bento.muted)
                    }
                }
                .padding(20)
            }
        }
    }

    private func alertTile(_ alert: AlertItem) -> some View {
        Button { state.markAlertRead(alert) } label: {
            HStack(spacing: 14) {
                Image(systemName: alertIcon(for: alert.kind))
                    .foregroundStyle(alert.kind == .failed ? Bento.red : Bento.success)
                    .font(.system(size: 22))
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(alert.kind == .failed ? Bento.redSoft : Bento.successSoft))
                VStack(alignment: .leading, spacing: 4) {
                    Text(alert.title).font(.system(size: 16, weight: .semibold, design: .rounded)).foregroundStyle(Bento.text)
                    Text(alert.body).font(.bentoBody(13)).foregroundStyle(Bento.muted)
                    Text(alert.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.monoBody(11)).foregroundStyle(Bento.faint)
                }
                Spacer()
                if !alert.isRead { Circle().fill(Bento.amber).frame(width: 9, height: 9) }
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(alert.isRead ? Bento.surface : Bento.surface2))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Bento.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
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
