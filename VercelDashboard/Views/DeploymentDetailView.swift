import SwiftUI

struct DeploymentDetailView: View {
    let deployment: VercelDeployment
    @EnvironmentObject var state: AppState
    @StateObject private var vm = DeploymentsViewModel()
    @State private var pendingAction: DeploymentAction?
    @State private var showLogs = false

    var body: some View {
        ZStack {
            Glass.background.ignoresSafeArea()
            GridBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(deployment.name ?? "Deployment").font(.serifTitle(30)).foregroundStyle(.white)
                    MonoStatusLabel(text: "\(deployment.displayState.label) · \(deployment.target ?? "") · \(deployment.url ?? "")", dot: deployment.displayState.color)
                    GlassCard {
                        VStack(alignment: .leading, spacing: 8) {
                            detailRow("Branch", deployment.branch ?? "main")
                            detailRow("Commit", deployment.commitSha ?? "—")
                            detailRow("Message", deployment.commitMessage ?? "—")
                            detailRow("Author", deployment.author ?? "—")
                            detailRow("Created", deployment.createdDate?.formatted(date: .abbreviated, time: .shortened) ?? "—")
                            detailRow("URL", deployment.url ?? "—")
                        }
                    }
                    SectionHeader(title: "Actions")
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach([DeploymentAction.redeploy, .promote, .rollback, .cancel], id: \.self) { action in
                            Button {
                                pendingAction = action
                            } label: {
                                Text(action.label).font(.system(size: 15, weight: .semibold)).foregroundStyle(.white)
                                    .frame(maxWidth: .infinity).padding(.vertical, 14)
                                    .background(RoundedRectangle(cornerRadius: 16).fill(action.isDestructive ? Glass.red.opacity(0.25) : Color.white.opacity(0.09)))
                                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Glass.cardBorder, lineWidth: 1))
                            }
                        }
                    }
                    PinkPillButton(title: "View build logs") { showLogs = true }
                    if let msg = vm.actionMessage {
                        Text(msg).font(.system(size: 13, weight: .semibold)).foregroundStyle(Glass.amber)
                    }
                }
                .padding(20)
            }
        }
        .sheet(isPresented: $showLogs) { LogsView(deployment: deployment) }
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

    private func detailRow(_ label: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text(label).font(.monoLabel()).foregroundStyle(Glass.muted).frame(width: 80, alignment: .leading)
            Text(value).font(.system(size: 14)).foregroundStyle(.white)
            Spacer()
        }
    }
}

extension DeploymentAction: Identifiable {
    var id: String { rawValue }
}
