import SwiftUI

// Concept C · Bento Ops — Deployments.
// Board: "Tile timeline — each deploy a wide tile. Status color fills
// tile edge." Search across branch / commit / author, Production vs
// Preview segmented control, status chips, newest first, mono hashes.

struct DeploymentsView: View {
    @EnvironmentObject var state: AppState
    @StateObject private var vm = DeploymentsViewModel()

    private var deployments: [VercelDeployment] {
        vm.filteredDeployments(from: state).sorted { ($0.createdAt ?? 0) > ($1.createdAt ?? 0) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Deployments", trailing: "\(deployments.count) shown")
                SearchField(text: $vm.searchText, placeholder: "Search branch, commit, author")
                Picker("Environment", selection: $vm.environmentFilter) {
                    Text("All").tag("All")
                    Text("Production").tag("Production")
                    Text("Preview").tag("Preview")
                }
                .pickerStyle(.segmented)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        statusChip(nil, label: "All statuses")
                        ForEach(DeploymentState.allCases, id: \.self) { status in
                            statusChip(status, label: status.label)
                        }
                    }
                }
                ForEach(deployments) { deployment in
                    DeploymentTile(deployment: deployment) { vm.selectedDeployment = deployment }
                }
                if deployments.isEmpty {
                    BentoTile {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("No deployments match those filters.").font(.system(size: 16, weight: .semibold, design: .rounded)).foregroundStyle(Bento.text)
                            Text("Clear the search or pick a different status.").font(.bentoBody(14)).foregroundStyle(Bento.muted)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 20)
        }
        .refreshable { await state.refreshAll() }
        .sheet(item: $vm.selectedDeployment) { deployment in DeploymentDetailView(deployment: deployment) }
    }

    private func statusChip(_ status: DeploymentState?, label: String) -> some View {
        let selected = vm.statusFilter == status
        return Button {
            vm.statusFilter = status
        } label: {
            HStack(spacing: 6) {
                if let status { Circle().fill(status.color).frame(width: 7, height: 7) }
                Text(label).font(.system(size: 13, weight: .semibold, design: .rounded))
            }
            .foregroundStyle(selected ? Bento.background : Bento.muted)
            .padding(.horizontal, 14).padding(.vertical, 8)
            .background(Capsule().fill(selected ? Bento.amber : Bento.surface2))
            .overlay(Capsule().stroke(selected ? Color.clear : Bento.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

/// A wide deployment tile — the deployment's status color fills the tile's
/// left edge (board rule), so status is visible at a glance.
struct DeploymentTile: View {
    let deployment: VercelDeployment
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 0) {
                Rectangle().fill(deployment.displayState.color).frame(width: 5)
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 8) {
                            Text(deployment.name ?? deployment.uid)
                                .font(.system(size: 17, weight: .semibold, design: .rounded)).foregroundStyle(Bento.text)
                            StatusPill(state: deployment.displayState)
                        }
                        Text("\(deployment.branch ?? "main") · \(shortSha(deployment.commitSha))")
                            .font(.monoHash()).foregroundStyle(Bento.muted).lineLimit(1)
                        Text(deployment.commitMessage ?? "")
                            .font(.bentoBody(13)).foregroundStyle(Bento.muted).lineLimit(1)
                        Text("\(deployment.target ?? "") · \(deployment.author ?? "") · \(timeAgo(deployment.createdDate))")
                            .font(.monoBody(11)).foregroundStyle(Bento.faint)
                    }
                    Spacer()
                    Image(systemName: "chevron.right").foregroundStyle(Bento.faint)
                }
                .padding(16)
            }
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Bento.surface))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Bento.border, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func shortSha(_ sha: String?) -> String {
        guard let sha else { return "—" }
        return String(sha.prefix(7))
    }
}

// Backwards-compatible name used by LogsHomeView / ProjectDetailView.
typealias DeploymentRow = DeploymentTile
