import SwiftUI

// Concept A · Connect Token.
// Serif hero, Keychain promise, a black secure-field card, the steps to
// create a token, a terminal card, and Demo Mode as the quiet alternative.

struct ConnectTokenView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) var dismiss
    @StateObject private var vm = AuthViewModel()

    var body: some View {
        ZStack {
            ObsidianBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Connect\nVercel").font(.serifTitle(36)).foregroundStyle(.white)
                        MonoStatusLabel(text: "Token stays in Keychain · Sent only to api.vercel.com", dot: Glass.green)
                    }
                    GlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("PERSONAL ACCESS TOKEN").font(.monoLabel(10)).tracking(2).foregroundStyle(Glass.muted)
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
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    GlassCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("HOW IT WORKS").font(.monoLabel(10)).tracking(2).foregroundStyle(Glass.muted)
                            howRow(number: "1", text: "Create a token on vercel.com")
                            howRow(number: "2", text: "Paste it here — it is validated, then saved to the Keychain")
                            howRow(number: "3", text: "Your projects, deployments and logs load live")
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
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

    private func howRow(number: String, text: String) -> some View {
        HStack(spacing: 12) {
            Text(number)
                .font(.monoLabel())
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(Circle().fill(Glass.pink))
            Text(text).font(.system(size: 14)).foregroundStyle(.white)
            Spacer()
        }
    }
}
