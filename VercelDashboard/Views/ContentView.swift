import SwiftUI

// Concept C · Bento Ops navigation, v6 glass language — same five tabs
// and the same page layout as v5, but the navigation is now a floating
// glass pill tab bar (GlassTabBar in Design/BentoDesign.swift) instead
// of the solid warm-graphite bottom bar. Tabs: Home · Projects · Deploys
// · Logs · More. "More" holds Analytics, Usage, Alerts, Settings and
// Connect as a tile launcher grid.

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

    var body: some View {
        ZStack {
            BentoBackground()
            VStack(spacing: 0) {
                header
                switch tab {
                case .overview: HomeView()
                case .projects: ProjectsView()
                case .deployments: DeploymentsView()
                case .logs: LogsHomeView()
                case .more: MoreView()
                }
                Spacer(minLength: 0)
            }
            // Bottom clearance so page content never hides under the
            // floating glass pill tab bar.
            .padding(.bottom, 104)
        }
        // v6.1 tap fix: the tab bar used to live in a full-screen VStack
        // layered over the page, which swallowed taps meant for tiles.
        // As a bottom overlay it is only as large as the pill itself, so
        // only the pill is hit-testable and page taps reach their tiles.
        .overlay(alignment: .bottom) { GlassTabBar(tab: $tab) }
        .sheet(isPresented: $showConnect) { ConnectTokenView() }
        .sheet(isPresented: $showSettings) { SettingsView() }
        .onAppear {
            if !state.isConnected && !state.isDemoMode { state.enterDemoMode() }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(headerTitle)
                        .font(.bentoTitle(32))
                        .foregroundStyle(Bento.text)
                    Text(headerSubtitle)
                        .font(.bentoLabel(13))
                        .foregroundStyle(Bento.muted)
                }
                Spacer()
                HStack(spacing: 10) {
                    Button { showSettings = true } label: {
                        Image(systemName: "gearshape")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(Bento.text)
                            .frame(width: 46, height: 46)
                            .glassCircle()
                    }
                    Button { showConnect = true } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(Bento.background)
                            .frame(width: 46, height: 46)
                            .background(Circle().fill(Bento.amber))
                            .overlay(Circle().stroke(Color.white.opacity(0.30), lineWidth: 1).allowsHitTesting(false))
                            .shadow(color: Bento.amber.opacity(0.4), radius: 12, y: 4)
                    }
                }
            }
            StatusLabel(
                text: state.isDemoMode
                    ? "\(state.projects.count) projects · Demo mode · No token"
                    : "\(state.projects.count) projects · \(state.selectedTeam?.displayName ?? "Personal") · Live",
                dot: state.isDemoMode ? Bento.amber : Bento.success
            )
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    private var headerTitle: String {
        switch tab {
        case .overview: return "Good morning"
        case .projects: return "Projects"
        case .deployments: return "Deployments"
        case .logs: return "Logs"
        case .more: return "More"
        }
    }

    private var headerSubtitle: String {
        switch tab {
        case .overview: return "Your whole account, at a glance"
        case .projects: return "Search, pin, switch team"
        case .deployments: return "Production and preview"
        case .logs: return "Build and runtime logs"
        case .more: return "Analytics, usage, alerts"
        }
    }

}
