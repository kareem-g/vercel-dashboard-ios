import SwiftUI
import LocalAuthentication

// Concept B · Midnight navigation, v7 — Apple HIG, TabView +
// NavigationStack, Large Titles. Five tabs (Home · Projects · Deploys
// · Logs · More) — the board shows four (Home / Deploys / Stats / More),
// but hiding Projects and Logs inside More would drop two of the
// Vercat-parity areas the user asked to keep visible, so they stay
// top-level. The system tab bar is hidden and replaced by the single
// floating glass pill (GlassTabBar, functional layer only), placed with
// .overlay(alignment: .bottom) so only the pill is hit-testable.
// Face ID lock (Settings toggle) is enforced here for real.

enum Tab: String, CaseIterable {
    case overview, projects, deployments, logs, more
    var title: String {
        switch self {
        case .overview: return "Home"
        case .projects: return "Projects"
        case .deployments: return "Deploys"
        case .logs: return "Logs"
        case .more: return "More"
        }
    }
    var icon: String {
        switch self {
        case .overview: return "house"
        case .projects: return "square.grid.2x2"
        case .deployments: return "arrow.up.circle"
        case .logs: return "terminal"
        case .more: return "ellipsis"
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var state: AppState
    @State private var tab: Tab = .overview
    @State private var showConnect = false
    @State private var showSettings = false
    @AppStorage("faceIDLockEnabled") private var faceIDLockEnabled = false
    @State private var locked = false
    @State private var lockError: String?

    var body: some View {
        ZStack {
            TabView(selection: $tab) {
                navRoot("Overview") { HomeView() }
                    .tag(Tab.overview)
                navRoot("Projects") { ProjectsView() }
                    .tag(Tab.projects)
                navRoot("Deployments") { DeploymentsView() }
                    .tag(Tab.deployments)
                navRoot("Logs") { LogsHomeView() }
                    .tag(Tab.logs)
                navRoot("More") { MoreView() }
                    .tag(Tab.more)
            }
            .toolbar(.hidden, for: .tabBar)
            .background(Midnight.background.ignoresSafeArea())
        }
        .overlay(alignment: .bottom) { GlassTabBar(tab: $tab) }
        .sheet(isPresented: $showConnect) { NavigationStack { ConnectTokenView() } }
        .sheet(isPresented: $showSettings) { NavigationStack { SettingsView() } }
        .onAppear {
            if !state.isConnected && !state.isDemoMode { state.enterDemoMode() }
            if faceIDLockEnabled { authenticate() }
        }
        .overlay {
            if locked {
                ZStack {
                    Midnight.background.ignoresSafeArea()
                    VStack(spacing: 20) {
                        Image(systemName: "faceid")
                            .font(.system(size: 56))
                            .foregroundStyle(Midnight.accent)
                        Text("Vercel Dashboard is locked")
                            .font(.appTitle(22)).foregroundStyle(Midnight.text)
                        Text("Unlock with Face ID or your passcode to continue.")
                            .font(.appBody(17)).foregroundStyle(Midnight.secondary)
                            .multilineTextAlignment(.center)
                        if let lockError {
                            Text(lockError).font(.appBody(15)).foregroundStyle(Midnight.red)
                        }
                        PrimaryButton(title: "Unlock", systemImage: "faceid") { authenticate() }
                            .frame(maxWidth: 280)
                    }
                    .padding(32)
                }
            }
        }
    }

    /// One tab root: a NavigationStack with a Large Title and the
    /// standard gear / + toolbar items. Content scrolls under the bars.
    private func navRoot<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        NavigationStack {
            content()
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.large)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { showSettings = true } label: {
                            Image(systemName: "gearshape")
                                .frame(minWidth: 44, minHeight: 44)
                        }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { showConnect = true } label: {
                            Image(systemName: "plus")
                                .frame(minWidth: 44, minHeight: 44)
                        }
                    }
                }
        }
    }

    private func authenticate() {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            locked = false
            lockError = "Face ID / passcode is not available on this device."
            return
        }
        locked = true
        context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "Unlock Vercel Dashboard") { success, _ in
            Task { @MainActor in
                locked = !success
                lockError = success ? nil : "Could not unlock. Try again."
            }
        }
    }
}
