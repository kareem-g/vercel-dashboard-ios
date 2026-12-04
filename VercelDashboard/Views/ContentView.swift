import SwiftUI

// Concept A navigation: a floating pill tab bar — Overview · Projects ·
// Deploys · Logs · More — over the obsidian canvas. "More" holds
// Analytics, Usage, Alerts, Settings and Connect.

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
            ObsidianBackground()
            VStack(spacing: 0) {
                header
                switch tab {
                case .overview: HomeView()
                case .projects: ProjectsView()
                case .deployments: DeploymentsView()
                case .logs: LogsHomeView()
                case .more: MoreView()
                }
                Spacer(minLength: 96)
            }
            VStack {
                Spacer()
                glassTabBar
                    .padding(.horizontal, 20)
                    .padding(.bottom, 12)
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
                        .font(.serifTitle(34))
                        .foregroundStyle(.white)
                    Text(headerSubtitle)
                        .font(.monoLabel())
                        .tracking(2)
                        .foregroundStyle(Glass.muted)
                }
                Spacer()
                HStack(spacing: 10) {
                    Button { showSettings = true } label: {
                        Image(systemName: "gearshape")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 46, height: 46)
                            .background(Circle().fill(.white.opacity(0.08)))
                            .overlay(Circle().stroke(Glass.cardBorder, lineWidth: 1))
                    }
                    Button { showConnect = true } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 46, height: 46)
                            .background(Circle().fill(Glass.pink))
                            .shadow(color: Glass.pink.opacity(0.4), radius: 12, y: 4)
                    }
                }
            }
            MonoStatusLabel(
                text: state.isDemoMode
                    ? "\(state.projects.count) projects · Demo Mode · No token"
                    : "\(state.projects.count) projects · \(state.selectedTeam?.displayName ?? "Personal") · Live",
                dot: state.isDemoMode ? Glass.amber : Glass.green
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
        case .overview: return "All projects at a glance"
        case .projects: return "Search · Pin · Switch team"
        case .deployments: return "Production & preview"
        case .logs: return "Build & runtime logs"
        case .more: return "Analytics · Usage · Alerts"
        }
    }

    private var glassTabBar: some View {
        HStack(spacing: 0) {
            ForEach(Tab.allCases, id: \.self) { item in
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { tab = item }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: item.icon)
                            .font(.system(size: 20, weight: .semibold))
                        Text(item.title)
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundStyle(tab == item ? .white : Glass.faint)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(tab == item ? Color.white.opacity(0.10) : Color.clear)
                    .clipShape(Capsule())
                }
            }
        }
        .padding(6)
        .glassTabBarStyle()
    }
}
