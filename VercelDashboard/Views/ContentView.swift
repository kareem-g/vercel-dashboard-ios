import SwiftUI

enum Tab: String, CaseIterable {
    case projects, deployments, usage, alerts
    var title: String {
        switch self {
        case .projects: return "Projects"
        case .deployments: return "Deploys"
        case .usage: return "Usage"
        case .alerts: return "Alerts"
        }
    }
    var icon: String {
        switch self {
        case .projects: return "square.grid.2x2"
        case .deployments: return "arrow.up.circle"
        case .usage: return "chart.bar"
        case .alerts: return "bell"
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var state: AppState
    @State private var tab: Tab = .projects
    @State private var showConnect = false
    @State private var showSettings = false

    var body: some View {
        ZStack {
            Glass.background.ignoresSafeArea()
            GridBackground()
            VStack(spacing: 0) {
                header
                switch tab {
                case .projects: ProjectsView()
                case .deployments: DeploymentsView()
                case .usage: UsageView()
                case .alerts: AlertsView()
                }
                Spacer(minLength: 90)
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
                Text("Vercel\nDashboard")
                    .font(.serifTitle(36))
                    .foregroundStyle(.white)
                    .lineSpacing(2)
                Spacer()
                HStack(spacing: 10) {
                    Button { showSettings = true } label: {
                        Image(systemName: "questionmark")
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
                            .background(Circle().fill(.white.opacity(0.08)))
                            .overlay(Circle().stroke(Glass.cardBorder, lineWidth: 1))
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

    private var glassTabBar: some View {
        HStack(spacing: 0) {
            ForEach(Tab.allCases, id: \.self) { item in
                Button {
                    tab = item
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: item.icon)
                            .font(.system(size: 20, weight: .semibold))
                        Text(item.title)
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundStyle(tab == item ? .white : Glass.faint)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(tab == item ? Color.white.opacity(0.10) : Color.clear)
                    .clipShape(Capsule())
                }
            }
            Button {
                showSettings = true
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: "gearshape").font(.system(size: 20, weight: .semibold))
                    Text("Settings").font(.system(size: 11, weight: .semibold))
                }
                .foregroundStyle(Glass.faint)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            }
        }
        .padding(6)
        .glassTabBarStyle()
    }
}
