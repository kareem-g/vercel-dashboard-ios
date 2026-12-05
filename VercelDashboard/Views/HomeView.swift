import SwiftUI

// Concept B · Midnight — Overview (board phone 01).
// Hero card: "Requests · 24h" big number + 7-bar chart. Then a Health
// grouped list (every project's latest deployment state), the latest
// deployment, the project list, and an alerts card. The glass search
// island (board) floats bottom-right and opens global search.
// Analytics figures are Demo data unless a live token is connected —
// the Web Analytics endpoint is not part of the public REST API this
// client uses, so the numbers are labelled DEMO and never passed off
// as live.

struct HomeView: View {
    @EnvironmentObject var state: AppState
    @State private var showSearch = false
    @State private var showAnalytics = false
    @State private var showUsage = false
    @State private var showAlerts = false

    private var latestDeployment: VercelDeployment? {
        state.deployments.sorted { ($0.createdAt ?? 0) > ($1.createdAt ?? 0) }.first
    }
    private var readyCount: Int { state.deployments.filter { $0.displayState == .ready }.count }
    private var buildingCount: Int { state.deployments.filter { [.building, .queued, .initializing].contains($0.displayState) }.count }
    private var failedCount: Int { state.deployments.filter { $0.displayState == .error }.count }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Hero card — board: Requests · 24h, 12,408, ▲ 18%.
                NavigationLink { AnalyticsView() } label: {
                    MidnightCard {
                        VStack(alignment: .leading, spacing: 8) {
                            CaptionLabel(text: "Requests · 24h")
                            Text("12,408")
                                .font(.displayTitle(34)).foregroundStyle(Midnight.text)
                            Text("▲ 18% vs yesterday · storefront · production")
                                .font(.appBody(15)).foregroundStyle(Midnight.green)
                            BarChart(values: barChartValues(seed: "requests-24h"), color: Midnight.accent, highlightLast: true)
                            HStack {
                                Text(state.isDemoMode ? "Demo data" : "Demo data — live analytics need Web Analytics")
                                    .font(.appLabel(12)).foregroundStyle(Midnight.orange)
                                Spacer()
                                Text("Analytics ›").font(.appBody(15)).foregroundStyle(Midnight.accent)
                            }
                        }
                    }
                }
                .buttonStyle(.plain)

                // Health — every project's latest deployment state.
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(title: "Health", trailing: "\(readyCount) ready · \(buildingCount) building · \(failedCount) failed")
                    MidnightCard {
                        VStack(spacing: 0) {
                            ForEach(Array(state.projects.enumerated()), id: \.element.id) { index, project in
                                let projectState = state.deployments.first { $0.name == project.name }?.displayState ?? .ready
                                NavigationLink { ProjectDetailView(project: project) } label: {
                                    HStack(spacing: 12) {
                                        LiveDot(color: projectState.color)
                                        Text(project.name)
                                            .font(.appBody(17)).foregroundStyle(Midnight.text).lineLimit(1)
                                        Spacer()
                                        Text(projectState.label)
                                            .font(.appBody(15)).foregroundStyle(projectState.color)
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 13, weight: .semibold))
                                            .foregroundStyle(Midnight.tertiary)
                                    }
                                    .frame(minHeight: 56)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                if index < state.projects.count - 1 {
                                    Divider().background(Midnight.separator.opacity(0.5))
                                }
                            }
                            if state.projects.isEmpty {
                                Text("No projects yet.").font(.appBody(17)).foregroundStyle(Midnight.secondary)
                                    .frame(minHeight: 56, alignment: .leading)
                            }
                        }
                    }
                }

                // Latest deployment.
                if let latest = latestDeployment {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: "Latest deployment")
                        NavigationLink { DeploymentDetailView(deployment: latest) } label: {
                            MidnightCard {
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        CaptionLabel(text: "Latest deployment")
                                        Spacer()
                                        StatusPill(state: latest.displayState)
                                    }
                                    Text(latest.name ?? latest.uid)
                                        .font(.appTitle(20)).foregroundStyle(Midnight.text)
                                    Text("\(latest.branch ?? "main") · \(shortSha(latest.commitSha)) · \(timeAgo(latest.createdDate))")
                                        .font(.monoHash()).foregroundStyle(Midnight.secondary)
                                    Text(latest.commitMessage ?? "")
                                        .font(.appBody(15)).foregroundStyle(Midnight.secondary).lineLimit(2)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }

                // Projects.
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(title: "Projects", trailing: "\(state.projects.count) total")
                    MidnightCard {
                        VStack(spacing: 0) {
                            ForEach(Array(state.projects.enumerated()), id: \.element.id) { index, project in
                                NavigationLink { ProjectDetailView(project: project) } label: {
                                    HStack(spacing: 12) {
                                        RowIcon(systemName: "folder", color: Midnight.accent)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(project.name)
                                                .font(.appBody(17)).foregroundStyle(Midnight.text).lineLimit(1)
                                            Text(project.framework ?? "static")
                                                .font(.appBody(14)).foregroundStyle(Midnight.secondary)
                                        }
                                        Spacer()
                                        Text(project.productionURL ?? "No domain")
                                            .font(.monoHash(11)).foregroundStyle(Midnight.tertiary).lineLimit(1)
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 13, weight: .semibold))
                                            .foregroundStyle(Midnight.tertiary)
                                    }
                                    .frame(minHeight: 56)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                if index < state.projects.count - 1 {
                                    Divider().background(Midnight.separator.opacity(0.5))
                                }
                            }
                        }
                    }
                }

                // Alerts card.
                NavigationLink { AlertsView() } label: {
                    MidnightCard {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                CaptionLabel(text: "Alerts")
                                Spacer()
                                if state.alerts.contains(where: { !$0.isRead }) {
                                    Circle().fill(Midnight.orange).frame(width: 9, height: 9)
                                }
                            }
                            if let alert = state.alerts.first {
                                Text(alert.title).font(.appTitle(17)).foregroundStyle(Midnight.text)
                                Text(alert.body).font(.appBody(15)).foregroundStyle(Midnight.secondary).lineLimit(1)
                            } else {
                                Text("No alerts — everything is quiet.").font(.appBody(17)).foregroundStyle(Midnight.secondary)
                            }
                        }
                    }
                }
                .buttonStyle(.plain)

                if state.isDemoMode {
                    HStack {
                        Image(systemName: "info.circle").foregroundStyle(Midnight.orange)
                        Text("Demo mode — sample data. Connect a Vercel token for your live account.")
                            .font(.appBody(14)).foregroundStyle(Midnight.secondary)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 104)
        }
        .refreshable { await state.refreshAll() }
        .overlay(alignment: .bottomTrailing) {
            GlassSearchIsland { showSearch = true }
                .padding(.trailing, 20)
                .padding(.bottom, 116)
        }
        .sheet(isPresented: $showSearch) { NavigationStack { GlobalSearchView() } }
        .background(Midnight.background)
    }

    private func shortSha(_ sha: String?) -> String {
        guard let sha else { return "—" }
        return String(sha.prefix(7))
    }
}
