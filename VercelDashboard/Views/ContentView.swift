import SwiftUI

// Concept C · Bento Ops navigation — a solid warm-graphite bottom bar
// (board: "Bottom bar · Tile grid"), not a floating pill. Tabs: Home ·
// Projects · Deploys · Logs · More. "More" holds Analytics, Usage, Alerts,
// Settings and Connect as a tile launcher grid.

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
                bottomBar
            }
        }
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
                            .background(Circle().fill(Bento.surface2))
                            .overlay(Circle().stroke(Bento.border, lineWidth: 1))
                    }
                    Button { showConnect = true } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(Bento.background)
                            .frame(width: 46, height: 46)
                            .background(Circle().fill(Bento.amber))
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

    private var bottomBar: some View {
        HStack(spacing: 0) {
            ForEach(Tab.allCases, id: \.self) { item in
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { tab = item }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: item.icon)
                            .font(.system(size: 20, weight: .semibold))
                        Text(item.title)
                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                        Capsule()
                            .fill(tab == item ? Bento.amber : Color.clear)
                            .frame(width: 20, height: 3)
                    }
                    .foregroundStyle(tab == item ? Bento.text : Bento.faint)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 10)
                    .padding(.bottom, 12)
                }
            }
        }
        .bentoBottomBarStyle()
    }
}
