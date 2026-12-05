import SwiftUI

// Concept B · Midnight — Settings.
// Inset grouped list: Account (Keychain token), Team, Privacy (Face ID
// lock — now actually enforced by ContentView via LocalAuthentication,
// not just a stored toggle), Notifications, Widgets, About with the
// independent-client disclosure.

struct SettingsView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) var dismiss
    @State private var showConnect = false
    @State private var showDisconnectConfirm = false
    @AppStorage("faceIDLockEnabled") private var faceIDLockEnabled = false

    var body: some View {
        List {
            Section("Account") {
                HStack(spacing: 12) {
                    RowIcon(systemName: "key.fill", color: Midnight.accent)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(state.isDemoMode ? "Demo mode" : "Connected")
                            .font(.appBody(17)).foregroundStyle(Midnight.text)
                        Text(state.isDemoMode
                             ? "Sample data only. No token is stored."
                             : "Token is stored in the iOS Keychain and sent only to api.vercel.com.")
                            .font(.appBody(14)).foregroundStyle(Midnight.secondary)
                    }
                    Spacer()
                    if state.isConnected { StatusPill(state: .ready) }
                }
                .frame(minHeight: 56)
                .listRowBackground(Midnight.card)
                Button(state.isConnected ? "Change token" : "Connect token") { showConnect = true }
                    .font(.appBody(17)).foregroundStyle(Midnight.accent)
                    .frame(minHeight: 56, alignment: .leading)
                    .listRowBackground(Midnight.card)
                if state.isConnected {
                    Button("Disconnect", role: .destructive) { showDisconnectConfirm = true }
                        .frame(minHeight: 56, alignment: .leading)
                        .listRowBackground(Midnight.card)
                }
            }
            Section("Team") {
                HStack(spacing: 12) {
                    RowIcon(systemName: "person.2.fill", color: Midnight.teal)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(state.selectedTeam?.displayName ?? "No team selected")
                            .font(.appBody(17)).foregroundStyle(Midnight.text)
                        Text("Switch teams from the Projects tab.")
                            .font(.appBody(14)).foregroundStyle(Midnight.secondary)
                    }
                    Spacer()
                }
                .frame(minHeight: 56)
                .listRowBackground(Midnight.card)
            }
            Section("Privacy") {
                Toggle(isOn: $faceIDLockEnabled) {
                    HStack(spacing: 12) {
                        RowIcon(systemName: "faceid", color: Midnight.accent)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Face ID lock").font(.appBody(17)).foregroundStyle(Midnight.text)
                            Text("Ask for Face ID or passcode when the app opens.")
                                .font(.appBody(14)).foregroundStyle(Midnight.secondary)
                        }
                    }
                }
                .tint(Midnight.accent)
                .frame(minHeight: 56)
                .listRowBackground(Midnight.card)
            }
            Section("Alerts") {
                NavigationLink { NotificationsView() } label: {
                    HStack(spacing: 12) {
                        RowIcon(systemName: "bell.badge", color: Midnight.orange)
                        Text("Notifications").font(.appBody(17)).foregroundStyle(Midnight.text)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold)).foregroundStyle(Midnight.tertiary)
                    }
                    .frame(minHeight: 56)
                }
                .listRowBackground(Midnight.card)
                NavigationLink { WidgetsView() } label: {
                    HStack(spacing: 12) {
                        RowIcon(systemName: "square.grid.2x2", color: Midnight.green)
                        Text("Home-screen widgets").font(.appBody(17)).foregroundStyle(Midnight.text)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold)).foregroundStyle(Midnight.tertiary)
                    }
                    .frame(minHeight: 56)
                }
                .listRowBackground(Midnight.card)
            }
            Section("About") {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Vercel Dashboard — an independent client.")
                        .font(.appTitle(17)).foregroundStyle(Midnight.text)
                    Text("Not affiliated with or endorsed by Vercel, Inc. Uses the public Vercel REST API. Version 1.0.0 · iOS 17+ · SwiftUI · Midnight (Apple HIG + Liquid Glass).")
                        .font(.appBody(14)).foregroundStyle(Midnight.secondary)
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
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") { dismiss() }.frame(minWidth: 44, minHeight: 44)
            }
        }
        .sheet(isPresented: $showConnect) { NavigationStack { ConnectTokenView() } }
        .alert("Disconnect?", isPresented: $showDisconnectConfirm) {
            Button("Disconnect", role: .destructive) { state.disconnect() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This removes the Vercel token from the Keychain and switches to Demo Mode.")
        }
    }
}
