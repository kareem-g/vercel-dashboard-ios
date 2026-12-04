import SwiftUI

// Concept C · Bento Ops — Home.
// Board: "Bento grid: 1 large + 2 medium + 3 small tiles. Entire health
// in one screen, no scroll." Large: visitors chart (amber tile, board
// hero). Medium: deploys + errors. Small: spend, domains, cron. Then a
// wide latest-deployment tile, a 2-column project tile grid, and alerts.

struct HomeView: View {
    @EnvironmentObject var state: AppState
    @State private var selectedProject: VercelProject?
    @State private var selectedDeployment: VercelDeployment?
    @State private var showAnalytics = false
    @State private var showUsage = false
    @State private var showAlerts = false

    private var latestDeployment: VercelDeployment? {
        state.deployments.sorted { ($0.createdAt ?? 0) > ($1.createdAt ?? 0) }.first
    }
    private var readyCount: Int { state.deployments.filter { $0.displayState == .ready }.count }
    private var buildingCount: Int { state.deployments.filter { [.building, .queued, .initializing].contains($0.displayState) }.count }
    private var failedCount: Int { state.deployments.filter { $0.displayState == .error }.count }
    private var visitors24h: Int { DemoData.analytics.visitors / 7 }

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // 1 large tile — visitors chart, amber (board hero tile).
                Button { showAnalytics = true } label: {
                    BentoTile(highlighted: true) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                TileLabel(text: "Visitors · Today", color: Bento.background.opacity(0.7))
                                Spacer()
                                Text("Expand chart ↗").font(.bentoLabel(12)).foregroundStyle(Bento.background.opacity(0.8))
                            }
                            Text(formatCount(12_483))
                                .font(.bentoNumber(36)).foregroundStyle(Bento.background)
                            Text("↑ 18% vs yesterday · Deploys 24 · Errors 3 · Spend $18.40")
                                .font(.bentoBody(13)).foregroundStyle(Bento.background.opacity(0.8))
                            Sparkline(points: sparklinePoints(seed: "visitors-24h", base: 120), color: Bento.background)
                                .frame(height: 44)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .buttonStyle(.plain)

                // 2 medium tiles — deploys + errors.
                LazyVGrid(columns: columns, spacing: 12) {
                    mediumTile(label: "Deploys", value: "\(state.deployments.count)", sub: "\(readyCount) live · \(buildingCount) building", color: Bento.success) {
                        if let latest = latestDeployment { selectedDeployment = latest }
                    }
                    mediumTile(label: "Errors", value: "\(failedCount)", sub: failedCount > 0 ? "Needs attention" : "All clear", color: failedCount > 0 ? Bento.red : Bento.success) {
                        showAlerts = true
                    }
                    // 3 small tiles — spend, domains, cron.
                    smallTile(label: "Spend", value: "$18.40", sub: "This cycle") { showUsage = true }
                    smallTile(label: "Domains", value: "\(DemoData.domains.count)", sub: "Connected") { }
                    smallTile(label: "Cron", value: "\(DemoData.cronJobs.count)", sub: "Jobs scheduled") { }
                    smallTile(label: "Projects", value: "\(state.projects.count)", sub: state.isDemoMode ? "Demo mode" : "Live") { }
                }

                // Wide latest-deployment tile.
                if let latest = latestDeployment {
                    Button { selectedDeployment = latest } label: {
                        BentoTile {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    TileLabel(text: "Latest deployment")
                                    Spacer()
                                    StatusPill(state: latest.displayState)
                                }
                                Text(latest.name ?? latest.uid)
                                    .font(.bentoTitle(20)).foregroundStyle(Bento.text)
                                Text("\(latest.branch ?? "main") · \(shortSha(latest.commitSha)) · \(timeAgo(latest.createdDate))")
                                    .font(.monoHash()).foregroundStyle(Bento.muted)
                                Text(latest.commitMessage ?? "")
                                    .font(.bentoBody(14)).foregroundStyle(Bento.muted).lineLimit(2)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .buttonStyle(.plain)
                    .sensoryFeedback(.success, trigger: latest.displayState == .ready)
                }

                // Project tiles — 2-column grid, live pulse on active.
                SectionHeader(title: "Projects", trailing: "\(state.projects.count) total")
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(state.projects) { project in
                        projectTile(project)
                    }
                }

                // Alerts tile.
                Button { showAlerts = true } label: {
                    BentoTile {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                TileLabel(text: "Alerts")
                                Spacer()
                                if state.alerts.contains(where: { !$0.isRead }) {
                                    Circle().fill(Bento.amber).frame(width: 9, height: 9)
                                }
                            }
                            if let alert = state.alerts.first {
                                Text(alert.title).font(.system(size: 16, weight: .semibold, design: .rounded)).foregroundStyle(Bento.text)
                                Text(alert.body).font(.bentoBody(13)).foregroundStyle(Bento.muted).lineLimit(1)
                            } else {
                                Text("No alerts — everything is quiet.").font(.bentoBody(14)).foregroundStyle(Bento.muted)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 20)
        }
        .refreshable { await state.refreshAll() }
        .sheet(item: $selectedProject) { project in ProjectDetailView(project: project) }
        .sheet(item: $selectedDeployment) { deployment in DeploymentDetailView(deployment: deployment) }
        .sheet(isPresented: $showAnalytics) { AnalyticsView() }
        .sheet(isPresented: $showUsage) { UsageView() }
        .sheet(isPresented: $showAlerts) { AlertsView() }
    }

    private func mediumTile(label: String, value: String, sub: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            BentoTile {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Circle().fill(color).frame(width: 8, height: 8)
                        TileLabel(text: label)
                    }
                    Text(value).font(.bentoNumber(28)).foregroundStyle(Bento.text)
                    Text(sub).font(.bentoBody(12)).foregroundStyle(Bento.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .buttonStyle(.plain)
    }

    private func smallTile(label: String, value: String, sub: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            BentoTile {
                VStack(alignment: .leading, spacing: 4) {
                    TileLabel(text: label)
                    Text(value).font(.bentoNumber(22)).foregroundStyle(Bento.text)
                    Text(sub).font(.bentoBody(12)).foregroundStyle(Bento.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .buttonStyle(.plain)
    }

    private func projectTile(_ project: VercelProject) -> some View {
        Button { selectedProject = project } label: {
            BentoTile {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        LiveDot(color: projectState(for: project).color)
                        Spacer()
                        Button { state.togglePin(project) } label: {
                            Image(systemName: project.isPinned ? "pin.fill" : "pin")
                                .foregroundStyle(project.isPinned ? Bento.amber : Bento.faint)
                        }
                        .buttonStyle(.plain)
                    }
                    Text(project.name)
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(Bento.text).lineLimit(1)
                    Text(project.framework ?? "static")
                        .font(.monoBody(12)).foregroundStyle(Bento.muted)
                    Text(project.productionURL ?? "No domain")
                        .font(.monoHash(11)).foregroundStyle(Bento.faint).lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .buttonStyle(.plain)
    }

    private func projectState(for project: VercelProject) -> DeploymentState {
        state.deployments.first { $0.name == project.name }?.displayState ?? .ready
    }

    private func shortSha(_ sha: String?) -> String {
        guard let sha else { return "—" }
        return String(sha.prefix(7))
    }
}
