import SwiftUI

// Concept A · Overview (Home)
// Hero: "All projects are live" + the latest deployment card, which lifts
// when it turns Ready. Below: health counts, a Visitors-24h hero metric
// with sparkline, live-dot project rows, a spend preview and recent alerts.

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

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                heroCard
                healthRow
                trafficCard
                SectionHeader(title: "Projects", trailing: "\(state.projects.count) total")
                ForEach(state.projects) { project in
                    projectRow(project)
                }
                spendPreview
                alertsPreview
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
        }
        .refreshable { await state.refreshAll() }
        .sheet(item: $selectedProject) { project in ProjectDetailView(project: project) }
        .sheet(item: $selectedDeployment) { deployment in DeploymentDetailView(deployment: deployment) }
        .sheet(isPresented: $showAnalytics) { AnalyticsView() }
        .sheet(isPresented: $showUsage) { UsageView() }
        .sheet(isPresented: $showAlerts) { AlertsView() }
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(failedCount > 0 ? "Something needs attention" : "All projects are live")
                .font(.serifTitle(28))
                .foregroundStyle(.white)
            if let latest = latestDeployment {
                Button { selectedDeployment = latest } label: {
                    GlassCard {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("LATEST DEPLOYMENT").font(.monoLabel(10)).tracking(2).foregroundStyle(Glass.muted)
                                Spacer()
                                StatusPill(state: latest.displayState)
                            }
                            Text(latest.name ?? latest.uid)
                                .font(.system(size: 20, weight: .bold))
                                .foregroundStyle(.white)
                            Text("\(latest.branch ?? "main") · \(shortSha(latest.commitSha)) · \(timeAgo(latest.createdDate))")
                                .font(.monoHash())
                                .foregroundStyle(Glass.muted)
                            Text(latest.commitMessage ?? "")
                                .font(.system(size: 14))
                                .foregroundStyle(Glass.muted)
                                .lineLimit(2)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .buttonStyle(.plain)
                .sensoryFeedback(.success, trigger: latest.displayState == .ready)
            }
        }
    }

    private var healthRow: some View {
        HStack(spacing: 12) {
            healthChip(label: "Ready", count: readyCount, color: Glass.green)
            healthChip(label: "Building", count: buildingCount, color: Glass.amber)
            healthChip(label: "Failed", count: failedCount, color: Glass.red)
        }
    }

    private func healthChip(label: String, count: Int, color: Color) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Circle().fill(color).frame(width: 8, height: 8)
                    Text(label.uppercased()).font(.monoLabel(10)).tracking(1).foregroundStyle(Glass.muted)
                }
                Text("\(count)").font(.serifTitle(26)).foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var trafficCard: some View {
        Button { showAnalytics = true } label: {
            GlassCard {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("VISITORS · 24H").font(.monoLabel(10)).tracking(2).foregroundStyle(Glass.muted)
                        Spacer()
                        Text("Analytics →").font(.monoLabel(10)).foregroundStyle(Glass.blue)
                    }
                    Text(formatCount(DemoData.analytics.visitors / 7))
                        .font(.serifTitle(32))
                        .foregroundStyle(.white)
                    Sparkline(points: sparklinePoints(seed: "visitors-24h", base: 120), color: .white)
                        .frame(height: 44)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .buttonStyle(.plain)
    }

    private func projectRow(_ project: VercelProject) -> some View {
        Button { selectedProject = project } label: {
            HStack(spacing: 14) {
                StatusDot(state: projectState(for: project))
                VStack(alignment: .leading, spacing: 3) {
                    Text(project.name).font(.system(size: 18, weight: .semibold)).foregroundStyle(.white)
                    Text("\(project.framework ?? "static") · \(project.productionURL ?? "no domain")")
                        .font(.monoBody(12)).foregroundStyle(Glass.muted).lineLimit(1)
                }
                Spacer()
                Button { state.togglePin(project) } label: {
                    Image(systemName: project.isPinned ? "pin.fill" : "pin")
                        .foregroundStyle(project.isPinned ? Glass.pink : Glass.faint)
                }
                .buttonStyle(.plain)
                Image(systemName: "chevron.right").foregroundStyle(Glass.faint)
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Glass.card))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Glass.cardBorder, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var spendPreview: some View {
        Button { showUsage = true } label: {
            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("USAGE THIS CYCLE").font(.monoLabel(10)).tracking(2).foregroundStyle(Glass.muted)
                        Spacer()
                        Text("Usage →").font(.monoLabel(10)).foregroundStyle(Glass.blue)
                    }
                    Text("$\(String(format: "%.2f", DemoData.usage.usedDollars)) of $\(String(format: "%.2f", DemoData.usage.includedDollars)) included")
                        .font(.system(size: 17, weight: .semibold)).foregroundStyle(.white)
                    ProgressView(value: DemoData.usage.usedPercent)
                        .tint(Glass.pink)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .buttonStyle(.plain)
    }

    private var alertsPreview: some View {
        Button { showAlerts = true } label: {
            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("ALERTS").font(.monoLabel(10)).tracking(2).foregroundStyle(Glass.muted)
                        Spacer()
                        if state.alerts.contains(where: { !$0.isRead }) {
                            Circle().fill(Glass.pink).frame(width: 9, height: 9)
                        }
                    }
                    if let alert = state.alerts.first {
                        Text(alert.title).font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                        Text(alert.body).font(.system(size: 13)).foregroundStyle(Glass.muted).lineLimit(1)
                    } else {
                        Text("No alerts — everything is quiet.").font(.system(size: 14)).foregroundStyle(Glass.muted)
                    }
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
