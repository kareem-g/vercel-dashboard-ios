import Foundation

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var tokenInput = ""
    @Published var isSaving = false
    @Published var message: String?
    @Published var showDemoConfirm = false

    func connect(using state: AppState) async {
        let token = tokenInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !token.isEmpty else { message = "Paste a Vercel Personal Access Token first."; return }
        isSaving = true
        defer { isSaving = false }
        // Validate the token against Vercel before saving it.
        do {
            _ = try await VercelAPI.shared.currentUser(token: token)
            let ok = await state.connect(token: token)
            message = ok ? nil : "Could not save the token in the Keychain."
        } catch {
            message = error.localizedDescription
        }
    }
}
