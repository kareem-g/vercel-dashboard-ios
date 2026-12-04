import SwiftUI

struct ConnectTokenView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) var dismiss
    @StateObject private var vm = AuthViewModel()

    var body: some View {
        ZStack {
            Glass.background.ignoresSafeArea()
            GridBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Connect\nVercel").font(.serifTitle(36)).foregroundStyle(.white)
                    MonoStatusLabel(text: "Token stays in Keychain · Sent only to api.vercel.com", dot: Glass.green)
                    GlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Personal Access Token").font(.monoLabel()).foregroundStyle(Glass.muted)
                            SecureField("Paste token here", text: $vm.tokenInput)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .font(.monoBody())
                                .padding(12)
                                .background(Color.black.opacity(0.5))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            Text("Create one at vercel.com → Settings → Tokens. Give it read + write scopes for projects and deployments.")
                                .font(.system(size: 13)).foregroundStyle(Glass.muted)
                            if let message = vm.message {
                                Text(message).font(.system(size: 13, weight: .semibold)).foregroundStyle(Glass.amber)
                            }
                            HStack(spacing: 12) {
                                PinkPillButton(title: vm.isSaving ? "Connecting…" : "Connect", systemImage: "arrow.right") {
                                    Task { await vm.connect(using: state); if state.isConnected { dismiss() } }
                                }
                                .disabled(vm.isSaving)
                                GlassPillButton(title: "Demo Mode") {
                                    state.enterDemoMode(); dismiss()
                                }
                            }
                        }
                    }
                    TerminalCard(lines: [
                        ("# your token never leaves this phone", Glass.green),
                        ("$ vercel token --save-to-keychain", .white),
                        ("# except to api.vercel.com", Glass.green)
                    ])
                    if state.isConnected {
                        GlassPillButton(title: "Disconnect token") { state.disconnect() }
                    }
                }
                .padding(20)
            }
        }
    }
}
