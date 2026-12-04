import SwiftUI

// Concept A · Alerts — dashboard-style activity feed.
// Unread count, kind icons (red for failures, green for ships),
// tap to mark read, and the honest note that push / Live Activities
// need a server and are not in this client build.

struct AlertsView: View {
    @EnvironmentObject var state: AppState

    private var unreadCount: Int { state.alerts.filter { !$0.isRead }.count }

    var body: some View {
        ZStack {
            ObsidianBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Alerts").font(.serifTitle(30)).foregroundStyle(.white)
                        MonoStatusLabel(text: unreadCount > 0 ? "\(unreadCount) unread" : "All caught up", dot: unreadCount > 0 ? Glass.pink : Glass.green)
                    }
                    if state.alerts.isEmpty {
                        GlassCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("No alerts yet.").font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                                Text("When a deploy fails or ships, it will appear here.")
                                    .font(.system(size: 14)).foregroundStyle(Glass.muted)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    ForEach(state.alerts) { alert in
                        Button { state.markAlertRead(alert) } label: {
                            HStack(spacing: 14) {
                                Image(systemName: alertIcon(for: alert.kind))
                                    .foregroundStyle(alert.kind == .failed ? Glass.red : Glass.green)
                                    .font(.system(size: 22))
                                    .frame(width: 44, height: 44)
                                    .background(Circle().fill(alert.kind == .failed ? Glass.red.opacity(0.14) : Glass.green.opacity(0.14)))
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(alert.title).font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                                    Text(alert.body).font(.system(size: 13)).foregroundStyle(Glass.muted)
                                    Text(alert.date.formatted(date: .abbreviated, time: .shortened))
                                        .font(.monoBody(11)).foregroundStyle(Glass.faint)
                                }
                                Spacer()
                                if !alert.isRead { Circle().fill(Glass.pink).frame(width: 9, height: 9) }
                            }
                            .padding(16)
                            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(.white.opacity(alert.isRead ? 0.04 : 0.08)))
                            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Glass.cardBorder, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    GlassCard {
                        Text("Push notifications and Live Activities need a server / push provider and are not included in this client build — alerts are listed in-app. See README for how to add them.")
                            .font(.system(size: 13)).foregroundStyle(Glass.muted)
                    }
                }
                .padding(20)
            }
        }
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
