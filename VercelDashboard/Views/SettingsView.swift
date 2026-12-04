import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) var dismiss
    @State private var showConnect = false
    @State private var showDisconnectConfirm = false

    var body: some View {
        ZStack {
            Glass.background.ignoresSafeArea()
            GridBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Settings").font(.serifTitle(32)).foregroundStyle(.white)
                    SectionHeader(title: "Account")
                    GlassCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(state.isDemoMode ? "Demo Mode" : "Connected").font(.system(size: 17, weight: .semibold)).foregroundStyle(.white)
                            Text(state.isDemoMode
                                 ? "Sample data only. No token is stored."
                                 : "Token is stored in the iOS Keychain and sent only to api.vercel.com.")
                                .font(.system(size: 14)).foregroundStyle(Glass.muted)
                            HStack(spacing: 12) {
                                PinkPillButton(title: state.isConnected ? "Change token" : "Connect token") { showConnect = true }
                                if state.isConnected {
                                    GlassPillButton(title: "Disconnect") { showDisconnectConfirm = true }
                                }
                            }
                        }
                    }
                    SectionHeader(title: "Team")
                    GlassCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(state.selectedTeam?.displayName ?? "No team selected").font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                            Text("Switch teams from the Projects tab.").font(.system(size: 13)).foregroundStyle(Glass.muted)
                        }
                    }
                    SectionHeader(title: "About")
                    GlassCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Vercel Dashboard — an independent client.").font(.system(size: 15, weight: .semibold)).foregroundStyle(.white)
                            Text("Not affiliated with or endorsed by Vercel, Inc. Uses the public Vercel REST API. Version 1.0.0 · iOS 17+ · SwiftUI.")
                                .font(.system(size: 13)).foregroundStyle(Glass.muted)
                            Link("Vercel API docs", destination: URL(string: "https://vercel.com/docs/rest-api")!)
                                .font(.system(size: 14, weight: .semibold)).foregroundStyle(Glass.pink)
                        }
                    }
                    GlassPillButton(title: "Close") { dismiss() }
                }
                .padding(20)
            }
        }
        .sheet(isPresented: $showConnect) { ConnectTokenView() }
        .alert("Disconnect?", isPresented: $showDisconnectConfirm) {
            Button("Disconnect", role: .destructive) { state.disconnect() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This removes the Vercel token from the Keychain and switches to Demo Mode.")
        }
    }
}
