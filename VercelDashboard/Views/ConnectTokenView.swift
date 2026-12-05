import SwiftUI

// Concept B · Midnight — Connect Token.
// Large title, Keychain promise, a flat secure-field card, the three
// steps to create a token, a terminal card, and Demo Mode as the quiet
// alternative. System Blue primary action.

struct ConnectTokenView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) var dismiss
    @StateObject private var vm = AuthViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Connect Vercel").font(.displayTitle(34)).foregroundStyle(Midnight.text)
                    StatusLabel(text: "Token stays in Keychain · Sent only to api.vercel.com", dot: Midnight.green)
                }
                MidnightCard {
                    VStack(alignment: .leading, spacing: 12) {
                        CaptionLabel(text: "Personal access token")
                        FlatField {
                            SecureField("Paste token here", text: $vm.tokenInput)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .font(.monoBody())
                        }
                        Text("Create one at vercel.com → Settings → Tokens. Give it read + write scopes for projects and deployments.")
                            .font(.appBody(15)).foregroundStyle(Midnight.secondary)
                        if let message = vm.message {
                            Text(message).font(.appBody(15)).foregroundStyle(Midnight.orange)
                        }
                        PrimaryButton(title: vm.isSaving ? "Connecting…" : "Connect", systemImage: "arrow.right") {
                            Task { await vm.connect(using: state); if state.isConnected { dismiss() } }
                        }
                        .disabled(vm.isSaving)
                        SecondaryButton(title: "Demo mode") {
                            state.enterDemoMode(); dismiss()
                        }
                    }
                }
                MidnightCard {
                    VStack(alignment: .leading, spacing: 10) {
                        CaptionLabel(text: "How it works")
                        howRow(number: "1", text: "Create a token on vercel.com")
                        howRow(number: "2", text: "Paste it here — it is validated, then saved to the Keychain")
                        howRow(number: "3", text: "Your projects, deployments and logs load live")
                    }
                }
                LogTerminal(lines: [
                    ("# your token never leaves this phone", Midnight.green),
                    ("$ vercel token --save-to-keychain", Midnight.text),
                    ("# except to api.vercel.com", Midnight.green)
                ])
                if state.isConnected {
                    SecondaryButton(title: "Disconnect token") { state.disconnect() }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .background(Midnight.background)
        .navigationTitle("Connect")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") { dismiss() }.frame(minWidth: 44, minHeight: 44)
            }
        }
    }

    private func howRow(number: String, text: String) -> some View {
        HStack(spacing: 12) {
            Text(number)
                .font(.appLabel(13))
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(Circle().fill(Midnight.accent))
            Text(text).font(.appBody(17)).foregroundStyle(Midnight.text)
            Spacer()
        }
        .frame(minHeight: 44)
    }
}
