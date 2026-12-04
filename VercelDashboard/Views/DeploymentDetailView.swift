import SwiftUI

// Concept C · Bento Ops — Deployment Detail.
// Board: "Tiles for meta / build / logs stacked. Consistent with Home
// language." Status tile, meta tile, 2×2 action tiles behind a
// confirmation alert, a live build-log tile, preview URL as an amber link.

struct DeploymentDetailView: View {
    let deployment: VercelDeployment
    @EnvironmentObject var state: AppState
    @StateObject private var vm = DeploymentsViewModel()
    @StateObject private var logsVM = LogsViewModel()
    @State private var pendingAction: DeploymentAction?
    @State private var showLogs = false

    var body: some View {
        ZStack {
            BentoBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Status tile.
                    BentoTile {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                StatusPill(state: deployment.displayState)
                                Spacer()
                                Text(deployment.target ?? "")
                                    .font(.bentoLabel(12)).foregroundStyle(Bento.muted)
                            }
                            Text(deployment.name ?? "Deployment")
                                .font(.bentoTitle(30)).foregroundStyle(Bento.text)
                            Text(deployment.commitMessage ?? "")
                                .font(.bentoBody(15)).foregroundStyle(Bento.muted)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    // Meta tile.
                    BentoTile {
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
                                Text("Open preview").font(.system(size: 15, weight: .semibold, design: .rounded))
                            }
                            .foregroundStyle(Bento.link)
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
                                    Text(action.label).font(.system(size: 15, weight: .semibold, design: .rounded))
                                }
                                .foregroundStyle(action.isDestructive ? Bento.red : Bento.text)
                                .frame(maxWidth: .infinity).padding(.vertical, 14)
                                .background(RoundedRectangle(cornerRadius: 16).fill(action.isDestructive ? Bento.redSoft : Bento.surface2))
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Bento.border, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    if let message = vm.actionMessage {
                        Text(message).font(.bentoBody(13)).foregroundStyle(Bento.amber)
                    }
                    SectionHeader(title: "Build log", trailing: "Live")
                    LogTile(lines: logPreviewLines)
                    AmberPillButton(title: "View full logs") { showLogs = true }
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
            return [("# no log lines yet — open full logs to refresh", Bento.faint)]
        }
        return events.map { event in
            (event.message, levelColor(event.displayLevel))
        }
    }

    private func levelColor(_ level: String) -> Color {
        switch level.lowercased() {
        case "warning": return Bento.amber
        case "error": return Bento.red
        default: return Bento.success
        }
    }

    private func detailRow(_ label: String, _ value: String, mono: Bool) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(label).font(.bentoLabel(12)).foregroundStyle(Bento.muted)
                .frame(width: 72, alignment: .leading)
            Text(value)
                .font(mono ? .monoBody() : .bentoBody(14))
                .foregroundStyle(Bento.text)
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
