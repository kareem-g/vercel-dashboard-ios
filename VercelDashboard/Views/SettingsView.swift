import SwiftUI

// Concept C · Bento Ops — Settings.
// Board: "Tile groups with icons. Scannable at a glance." Account
// (Keychain token), team, Face ID lock preference, and About — with the
// independent-client disclosure.

struct SettingsView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) var dismiss
    @State private var showConnect = false
    @State private var showDisconnectConfirm = false
    @AppStorage("faceIDLockEnabled") private var faceIDLockEnabled = false

    var body: some View {
        ZStack {
            BentoBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Settings").font(.bentoTitle(32)).foregroundStyle(Bento.text)
                    SectionHeader(title: "Account")
                    BentoTile {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Image(systemName: "key.fill")
                                    .foregroundStyle(Bento.amber)
                                    .frame(width: 40, height: 40)
                                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Bento.amberSoft))
                                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.white.opacity(0.12), lineWidth: 1).allowsHitTesting(false))
                                Text(state.isDemoMode ? "Demo mode" : "Connected")
                                    .font(.system(size: 17, weight: .semibold, design: .rounded)).foregroundStyle(Bento.text)
                                Spacer()
                                if state.isConnected { StatusPill(state: .ready) }
                            }
                            Text(state.isDemoMode
                                 ? "Sample data only. No token is stored."
                                 : "Token is stored in the iOS Keychain and sent only to api.vercel.com.")
                                .font(.bentoBody(14)).foregroundStyle(Bento.muted)
                            HStack(spacing: 12) {
                                AmberPillButton(title: state.isConnected ? "Change token" : "Connect token") { showConnect = true }
                                if state.isConnected {
                                    BentoPillButton(title: "Disconnect") { showDisconnectConfirm = true }
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    SectionHeader(title: "Team")
                    BentoTile {
                        HStack(spacing: 12) {
                            Image(systemName: "person.2.fill")
                                .foregroundStyle(Bento.peach)
                                .frame(width: 40, height: 40)
                                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Bento.peachSoft))
                                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.white.opacity(0.12), lineWidth: 1).allowsHitTesting(false))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(state.selectedTeam?.displayName ?? "No team selected")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded)).foregroundStyle(Bento.text)
                                Text("Switch teams from the Projects tab.")
                                    .font(.bentoBody(13)).foregroundStyle(Bento.muted)
                            }
                            Spacer()
                        }
                    }
                    SectionHeader(title: "Privacy")
                    BentoTile {
                        VStack(alignment: .leading, spacing: 10) {
                            Toggle(isOn: $faceIDLockEnabled) {
                                HStack(spacing: 12) {
                                    Image(systemName: "faceid")
                                        .foregroundStyle(Bento.amber)
                                        .frame(width: 40, height: 40)
                                        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Bento.amberSoft))
                                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.white.opacity(0.12), lineWidth: 1).allowsHitTesting(false))
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text("Face ID lock").font(.system(size: 16, weight: .semibold, design: .rounded)).foregroundStyle(Bento.text)
                                        Text("Ask for Face ID when the app opens next time.")
                                            .font(.bentoBody(13)).foregroundStyle(Bento.muted)
                                    }
                                }
                            }
                            .tint(Bento.amber)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    SectionHeader(title: "About")
                    BentoTile {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Vercel Dashboard — an independent client.")
                                .font(.system(size: 15, weight: .semibold, design: .rounded)).foregroundStyle(Bento.text)
                            Text("Not affiliated with or endorsed by Vercel, Inc. Uses the public Vercel REST API. Version 1.0.0 · iOS 17+ · SwiftUI · Bento Ops.")
                                .font(.bentoBody(13)).foregroundStyle(Bento.muted)
                            Link("Vercel API docs", destination: URL(string: "https://vercel.com/docs/rest-api")!)
                                .font(.system(size: 14, weight: .semibold, design: .rounded)).foregroundStyle(Bento.link)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    BentoPillButton(title: "Close") { dismiss() }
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
