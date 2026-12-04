import SwiftUI

// Concept A · Deployments — dashboard-style feed.
// Search across branch / commit / author, Production vs Preview segmented
// control, status chips with live dots, newest first, mono commit hashes.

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
                    DeploymentRow(deployment: deployment) { vm.selectedDeployment = deployment }
                }
                if deployments.isEmpty {
                    GlassCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("No deployments match those filters.").font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                            Text("Clear the search or pick a different status.").font(.system(size: 14)).foregroundStyle(Glass.muted)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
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
                Text(label).font(.system(size: 13, weight: .semibold))
            }
            .foregroundStyle(selected ? .white : Glass.muted)
            .padding(.horizontal, 14).padding(.vertical, 8)
            .background(Capsule().fill(selected ? Glass.pink : Color.white.opacity(0.08)))
        }
        .buttonStyle(.plain)
    }
}

struct DeploymentRow: View {
    let deployment: VercelDeployment
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                StatusDot(state: deployment.displayState)
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text(deployment.name ?? deployment.uid)
                            .font(.system(size: 17, weight: .semibold)).foregroundStyle(.white)
                        StatusPill(state: deployment.displayState)
                    }
                    Text("\(deployment.branch ?? "main") · \(shortSha(deployment.commitSha))")
                        .font(.monoHash()).foregroundStyle(Glass.muted).lineLimit(1)
                    Text(deployment.commitMessage ?? "")
                        .font(.system(size: 13)).foregroundStyle(Glass.muted).lineLimit(1)
                    Text("\(deployment.target ?? "") · \(deployment.author ?? "") · \(timeAgo(deployment.createdDate))")
                        .font(.monoBody(11)).foregroundStyle(Glass.faint)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Glass.faint)
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Glass.card))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Glass.cardBorder, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func shortSha(_ sha: String?) -> String {
        guard let sha else { return "—" }
        return String(sha.prefix(7))
    }
}
