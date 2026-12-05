import SwiftUI
import UserNotifications

// Concept B · Midnight — Notifications. NEW in v7.
// Push notifications and Live Activities were missing entirely (v6 had
// only a note). Honest split, stated on the screen:
//  - Local test notifications are REAL: the app asks for permission
//    and schedules a local notification, so alert sound/badge can be
//    checked on the phone right now.
//  - Real push needs a server: APNs + a backend watching Vercel
//    webhooks. This client has no backend, so it cannot receive real
//    push. The toggles below are stored on-device and are what a
//    future backend would honour.
//  - Live Activities need an App Extension + push. What this build
//    has is a live in-app card: the currently building deployment,
//    ticking every second. It is labelled a preview, not a real
//    Live Activity.

struct NotificationsView: View {
    @EnvironmentObject var state: AppState
    @AppStorage("notifyFailed") private var notifyFailed = true
    @AppStorage("notifyShipped") private var notifyShipped = true
    @AppStorage("notifyPromoted") private var notifyPromoted = false
    @AppStorage("liveActivitiesEnabled") private var liveActivitiesEnabled = true
    @State private var permissionStatus: UNAuthorizationStatus = .notDetermined
    @State private var testMessage: String?

    private var buildingDeployment: VercelDeployment? {
        state.deployments.first { [.building, .queued, .initializing].contains($0.displayState) }
    }

    var body: some View {
        List {
            Section {
                HStack(spacing: 12) {
                    RowIcon(systemName: "bell.badge", color: Midnight.accent)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Notification permission").font(.appBody(17)).foregroundStyle(Midnight.text)
                        Text(permissionText).font(.appBody(14)).foregroundStyle(Midnight.secondary)
                    }
                    Spacer()
                    Button("Allow") { Task { _ = await NotificationManager.requestAuthorization(); permissionStatus = await NotificationManager.authorizationStatus() } }
                        .font(.appBody(17)).foregroundStyle(Midnight.accent)
                        .frame(minHeight: 44)
                }
                .frame(minHeight: 56)
                .listRowBackground(Midnight.card)
            } header: {
                Text("Push notifications")
            } footer: {
                Text("Real push needs a server: APNs plus a backend watching Vercel webhooks. This client has no backend, so these toggles are stored on-device and a future backend would honour them. The test button below is a real local notification.")
            }

            Section("Alert me when") {
                Toggle("A deploy fails", isOn: $notifyFailed)
                    .tint(Midnight.accent).frame(minHeight: 56).listRowBackground(Midnight.card)
                Toggle("A deploy ships", isOn: $notifyShipped)
                    .tint(Midnight.accent).frame(minHeight: 56).listRowBackground(Midnight.card)
                Toggle("A deploy is promoted", isOn: $notifyPromoted)
                    .tint(Midnight.accent).frame(minHeight: 56).listRowBackground(Midnight.card)
            }

            Section {
                Button {
                    Task {
                        let granted = await NotificationManager.requestAuthorization()
                        if granted {
                            NotificationManager.scheduleTest(
                                title: "Deploy failed",
                                body: "Test alert — blog · main · Fix: broken MDX import"
                            )
                            testMessage = "Test notification scheduled — it will arrive in 5 seconds."
                        } else {
                            testMessage = "Notifications are not allowed. Enable them in iOS Settings → Vercel Dashboard → Notifications."
                        }
                        permissionStatus = await NotificationManager.authorizationStatus()
                    }
                } label: {
                    HStack(spacing: 12) {
                        RowIcon(systemName: "bell.and.waves", color: Midnight.orange)
                        Text("Send test notification").font(.appBody(17)).foregroundStyle(Midnight.text)
                        Spacer()
                    }
                    .frame(minHeight: 56)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .listRowBackground(Midnight.card)
                if let testMessage {
                    Text(testMessage).font(.appBody(15)).foregroundStyle(Midnight.orange)
                        .listRowBackground(Midnight.card)
                }
            } header: {
                Text("Test")
            }

            Section {
                Toggle("Live Activities", isOn: $liveActivitiesEnabled)
                    .tint(Midnight.accent).frame(minHeight: 56).listRowBackground(Midnight.card)
                if liveActivitiesEnabled {
                    if let building = buildingDeployment {
                        LiveActivityPreview(deployment: building)
                            .listRowBackground(Midnight.card)
                    } else {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("No build in progress").font(.appTitle(17)).foregroundStyle(Midnight.text)
                            Text("When a deployment is building, its live card appears here with elapsed time — the same card a real Live Activity would show on the Lock Screen.")
                                .font(.appBody(15)).foregroundStyle(Midnight.secondary)
                        }
                        .frame(minHeight: 56, alignment: .leading)
                        .listRowBackground(Midnight.card)
                    }
                }
            } header: {
                Text("Live Activities")
            } footer: {
                Text("Preview only in this build. A real Live Activity needs an App Extension target plus push updates from a server, which this unsigned client build does not include.")
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Midnight.background)
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.large)
        .task { permissionStatus = await NotificationManager.authorizationStatus() }
    }

    private var permissionText: String {
        switch permissionStatus {
        case .authorized: return "Allowed"
        case .denied: return "Denied — enable in iOS Settings"
        case .provisional: return "Provisional"
        case .ephemeral: return "Ephemeral"
        default: return "Not asked yet"
        }
    }
}

/// The in-app Live Activity preview: ticks every second while a build
/// runs. Labelled a preview in the parent screen.
struct LiveActivityPreview: View {
    let deployment: VercelDeployment
    var body: some View {
        TimelineView(.periodic(from: Date(), by: 1)) { context in
            let elapsed = deployment.createdDate.map { context.date.timeIntervalSince($0) } ?? 0
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.up.circle.fill").foregroundStyle(Midnight.orange)
                    Text("Building · \(deployment.name ?? "")").font(.appTitle(17)).foregroundStyle(Midnight.text)
                    Spacer()
                    Text(formatted(elapsed)).font(.monoBody()).foregroundStyle(Midnight.secondary)
                }
                Text(deployment.commitMessage ?? "")
                    .font(.appBody(15)).foregroundStyle(Midnight.secondary).lineLimit(1)
                ProgressView().tint(Midnight.accent)
                Text("Live preview — not a real Live Activity").font(.appLabel(12)).foregroundStyle(Midnight.tertiary)
            }
            .frame(minHeight: 56, alignment: .leading)
        }
    }

    private func formatted(_ seconds: TimeInterval) -> String {
        let total = Int(seconds)
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
}
