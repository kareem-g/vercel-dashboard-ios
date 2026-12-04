import SwiftUI

// Concept A · Deployment Detail.
// Hero status card with the Concept A pill, commit facts in SF Mono,
// a 2×2 actions grid behind a confirmation alert, a live build-log
// terminal preview, and the preview URL as a blue link.

struct DeploymentDetailView: View {
    let deployment: VercelDeployment
    @EnvironmentObject var state: AppState
    @StateObject private var vm = DeploymentsViewModel()
    @StateObject private var logsVM = LogsViewModel()
    @State private var pendingAction: DeploymentAction?
    @State private var showLogs = false

    var body: some View {
        ZStack {
            ObsidianBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            StatusPill(state: deployment.displayState)
                            Spacer()
                            Text((deployment.target ?? "").uppercased())
                                .font(.monoLabel(10)).tracking(2).foregroundStyle(Glass.muted)
                        }
                        Text(deployment.name ?? "Deployment")
                            .font(.serifTitle(30)).foregroundStyle(.white)
                        Text(deployment.commitMessage ?? "")
                            .font(.system(size: 15)).foregroundStyle(Glass.muted)
                    }
                    GlassCard {
                        VStack(alignment: .leading, spacing: 10) {
                            detailRow("Branch", deployment.branch ?? "main", mono: true)
                            detailRow("Commit", shortSha(deployment.commitSha), mono: true)
                            detailRow("Author", deployment.author ?? "—", mono: false)
                            detailRow("Created", deployment.createdDate?.formatted(date: .abbreviated, time: .shortened) ?? "—", mono: false)
                            detailRow("URL", deployment.url ?? "—", mono: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    if let urlString = deployment.url, let url = URL(string: "https://" + urlString) {
                        Link(destination: url) {
                            HStack {
                                Image(systemName: "safari")
                                Text("Open preview").font(.system(size: 15, weight: .semibold))
                            }
                            .foregroundStyle(Glass.blue)
                        }
                    }
                    SectionHeader(title: "Actions")
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach([DeploymentAction.redeploy, .promote, .rollback, .cancel], id: \.self) { action in
                            Button {
                                pendingAction = action
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: actionIcon(action))
                                    Text(action.label).font(.system(size: 15, weight: .semibold))
                                }
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity).padding(.vertical, 14)
                                .background(RoundedRectangle(cornerRadius: 16).fill(action.isDestructive ? Glass.red.opacity(0.22) : Color.white.opacity(0.09)))
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Glass.cardBorder, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    if let message = vm.actionMessage {
                        Text(message).font(.system(size: 13, weight: .semibold)).foregroundStyle(Glass.amber)
                    }
                    SectionHeader(title: "Build log", trailing: "Live")
                    TerminalCard(lines: logPreviewLines)
                    PinkPillButton(title: "View full logs") { showLogs = true }
                }
                .padding(20)
            }
        }
        .sheet(isPresented: $showLogs) { LogsView(deployment: deployment) }
        .task { await logsVM.load(deployment: deployment, state: state) }
        .alert(item: $pendingAction) { action in
            Alert(
                title: Text(action.label),
                message: Text("This will \(action.label.lowercased()) \(deployment.name ?? "this deployment"). Are you sure?"),
                primaryButton: .destructive(Text(action.label)) {
                    Task { await vm.perform(action, on: deployment, state: state) }
                },
                secondaryButton: .cancel()
            )
        }
    }

    private var logPreviewLines: [(String, Color)] {
        let events = Array(logsVM.events.prefix(6))
        if events.isEmpty {
            return [("# no log lines yet — open full logs to refresh", Glass.faint)]
        }
        return events.map { event in
            (event.message, levelColor(event.displayLevel))
        }
    }

    private func levelColor(_ level: String) -> Color {
        switch level.lowercased() {
        case "warning": return Glass.amber
        case "error": return Glass.red
        default: return Glass.green
        }
    }

    private func detailRow(_ label: String, _ value: String, mono: Bool) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(label.uppercased()).font(.monoLabel(10)).tracking(1).foregroundStyle(Glass.muted)
                .frame(width: 72, alignment: .leading)
            Text(value)
                .font(mono ? .monoBody() : .system(size: 14))
                .foregroundStyle(.white)
            Spacer()
        }
    }

    private func actionIcon(_ action: DeploymentAction) -> String {
        switch action {
        case .redeploy: return "arrow.clockwise"
        case .promote: return "arrow.up.circle"
        case .rollback: return "arrow.uturn.backward"
        case .cancel: return "xmark.circle"
        }
    }

    private func shortSha(_ sha: String?) -> String {
        guard let sha else { return "—" }
        return String(sha.prefix(7))
    }
}

extension DeploymentAction: Identifiable {
    var id: String { rawValue }
}
