import SwiftUI

// Concept C · Bento Ops — Connect Token.
// Bold rounded hero, Keychain promise tile, a warm secure-field tile,
// the steps to create a token, a log tile, and Demo Mode as the quiet
// alternative. Amber primary action, peach secondary.

struct ConnectTokenView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) var dismiss
    @StateObject private var vm = AuthViewModel()

    var body: some View {
        ZStack {
            BentoBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Connect\nVercel").font(.bentoTitle(36)).foregroundStyle(Bento.text)
                        StatusLabel(text: "Token stays in Keychain · Sent only to api.vercel.com", dot: Bento.success)
                    }
                    BentoTile {
                        VStack(alignment: .leading, spacing: 12) {
                            TileLabel(text: "Personal access token")
                            SecureField("Paste token here", text: $vm.tokenInput)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .font(.monoBody())
                                .padding(12)
                                .background(Bento.tileDark)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            Text("Create one at vercel.com → Settings → Tokens. Give it read + write scopes for projects and deployments.")
                                .font(.bentoBody(13)).foregroundStyle(Bento.muted)
                            if let message = vm.message {
                                Text(message).font(.bentoBody(13)).foregroundStyle(Bento.amber)
                            }
                            HStack(spacing: 12) {
                                AmberPillButton(title: vm.isSaving ? "Connecting…" : "Connect", systemImage: "arrow.right") {
                                    Task { await vm.connect(using: state); if state.isConnected { dismiss() } }
                                }
                                .disabled(vm.isSaving)
                                PeachPillButton(title: "Demo mode") {
                                    state.enterDemoMode(); dismiss()
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    BentoTile {
                        VStack(alignment: .leading, spacing: 8) {
                            TileLabel(text: "How it works")
                            howRow(number: "1", text: "Create a token on vercel.com")
                            howRow(number: "2", text: "Paste it here — it is validated, then saved to the Keychain")
                            howRow(number: "3", text: "Your projects, deployments and logs load live")
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    LogTile(lines: [
                        ("# your token never leaves this phone", Bento.success),
                        ("$ vercel token --save-to-keychain", Bento.text),
                        ("# except to api.vercel.com", Bento.success)
                    ])
                    if state.isConnected {
                        BentoPillButton(title: "Disconnect token") { state.disconnect() }
                    }
                }
                .padding(20)
            }
        }
    }

    private func howRow(number: String, text: String) -> some View {
        HStack(spacing: 12) {
            Text(number)
                .font(.bentoLabel(13))
                .foregroundStyle(Bento.background)
                .frame(width: 28, height: 28)
                .background(Circle().fill(Bento.amber))
            Text(text).font(.bentoBody(14)).foregroundStyle(Bento.text)
            Spacer()
        }
    }
}
