import SwiftUI

// Concept B · Midnight — Deployment Detail.
// Status card, meta list, actions (Redeploy / Retry / Promote /
// Roll back / Cancel — Retry is new in v7, shown only for failed
// deployments; every action behind a confirmation), a live build-log
// preview, and the preview URL as a System Blue link.

struct DeploymentDetailView: View {
    let deployment: VercelDeployment
    @EnvironmentObject var state: AppState
    @StateObject private var vm = DeploymentsViewModel()
    @StateObject private var logsVM = LogsViewModel()
    @State private var pendingAction: DeploymentAction?
    @State private var showLogs = false

    private var actions: [DeploymentAction] {
        var list: [DeploymentAction] = [.redeploy]
        if deployment.displayState == .error { list.append(.retry) }
        list += [.promote, .rollback, .cancel]
        return list
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                MidnightCard {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            StatusPill(state: deployment.displayState)
                            Spacer()
                            Text(deployment.target ?? "")
                                .font(.appLabel(13)).foregroundStyle(Midnight.secondary)
                        }
                        Text(deployment.name ?? "Deployment")
                            .font(.displayTitle(28)).foregroundStyle(Midnight.text)
                        Text(deployment.commitMessage ?? "")
                            .font(.appBody(17)).foregroundStyle(Midnight.secondary)
                    }
                }
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(title: "Details")
                    MidnightCard {
                        VStack(spacing: 0) {
                            detailRow("Branch", deployment.branch ?? "main", mono: true)
                            detailRow("Commit", shortSha(deployment.commitSha), mono: true)
                            detailRow("Author", deployment.author ?? "—", mono: false)
                            detailRow("Created", deployment.createdDate?.formatted(date: .abbreviated, time: .shortened) ?? "—", mono: false)
                            detailRow("URL", deployment.url ?? "—", mono: true)
                        }
                    }
                }
                if let urlString = deployment.url, let url = URL(string: "https://" + urlString) {
                    Link(destination: url) {
                        HStack {
                            Image(systemName: "safari")
                            Text("Open preview").font(.appBody(17))
                        }
                        .foregroundStyle(Midnight.accent)
                    }
                    .frame(minHeight: 44)
                }
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(title: "Actions")
                    MidnightCard {
                        VStack(spacing: 0) {
                            ForEach(Array(actions.enumerated()), id: \.element) { index, action in
                                Button { pendingAction = action } label: {
                                    HStack(spacing: 12) {
                                        RowIcon(systemName: action.icon, color: action.isDestructive ? Midnight.red : Midnight.accent)
                                        Text(action.label)
                                            .font(.appBody(17))
                                            .foregroundStyle(action.isDestructive ? Midnight.red : Midnight.text)
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 13, weight: .semibold))
                                            .foregroundStyle(Midnight.tertiary)
                                    }
                                    .frame(minHeight: 56)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                if index < actions.count - 1 {
                                    Divider().background(Midnight.separator.opacity(0.5))
                                }
                            }
                        }
                    }
                    if let message = vm.actionMessage {
                        Text(message).font(.appBody(15)).foregroundStyle(Midnight.orange)
                    }
                }
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(title: "Build log", trailing: "Live")
                    LogTerminal(lines: logPreviewLines)
                    SecondaryButton(title: "View full logs") { showLogs = true }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .background(Midnight.background)
        .navigationTitle(deployment.name ?? "Deployment")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showLogs) { NavigationStack { LogsView(deployment: deployment) } }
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
            return [("# no log lines yet — open full logs to refresh", Midnight.tertiary)]
        }
        return events.map { event in
            (event.message, levelColor(event.displayLevel))
        }
    }

    private func levelColor(_ level: String) -> Color {
        switch level.lowercased() {
        case "warning": return Midnight.orange
        case "error": return Midnight.red
        default: return Midnight.green
        }
    }

    private func detailRow(_ label: String, _ value: String, mono: Bool) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(label).font(.appLabel(13)).foregroundStyle(Midnight.secondary)
                .frame(width: 72, alignment: .leading)
            Text(value)
                .font(mono ? .monoBody() : .appBody(17))
                .foregroundStyle(Midnight.text)
            Spacer()
        }
        .padding(.vertical, 6)
    }

    private func shortSha(_ sha: String?) -> String {
        guard let sha else { return "—" }
        return String(sha.prefix(7))
    }
}

extension DeploymentAction: Identifiable {
    var id: String { rawValue }
}
