import SwiftUI

// Concept B · Midnight — Deployments (board phone 02).
// Grouped list · 56pt rows. Search (branch / commit / author), Production
// vs Preview segmented control, status chips, and a project filter.
// Rows show the status dot, commit hash, message and time; tap pushes
// the deployment detail. "Builds" (CI runs) lives under More.

struct DeploymentsView: View {
    @EnvironmentObject var state: AppState
    @StateObject private var vm = DeploymentsViewModel()
    @State private var projectFilter: String = "All"

    private var deployments: [VercelDeployment] {
        vm.filteredDeployments(from: state)
            .filter { projectFilter == "All" || $0.name == projectFilter }
            .sorted { ($0.createdAt ?? 0) > ($1.createdAt ?? 0) }
    }

    var body: some View {
        List {
            Section {
                Picker("Environment", selection: $vm.environmentFilter) {
                    Text("All").tag("All")
                    Text("Production").tag("Production")
                    Text("Preview").tag("Preview")
                }
                .pickerStyle(.segmented)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: 4, leading: 20, bottom: 4, trailing: 20))

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        statusChip(nil, label: "All statuses")
                        ForEach(DeploymentState.allCases, id: \.self) { status in
                            statusChip(status, label: status.label)
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())

                Picker("Project", selection: $projectFilter) {
                    Text("All projects").tag("All")
                    ForEach(state.projects, id: \.id) { project in
                        Text(project.name).tag(project.name)
                    }
                }
                .listRowBackground(Midnight.card)
            }

            Section("Deployments · \(deployments.count) shown") {
                ForEach(deployments) { deployment in
                    DeploymentRow(deployment: deployment)
                }
                if deployments.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("No deployments match those filters.").font(.appBody(17)).foregroundStyle(Midnight.text)
                        Text("Clear the search or pick a different status.").font(.appBody(15)).foregroundStyle(Midnight.secondary)
                    }
                    .frame(minHeight: 56, alignment: .leading)
                    .listRowBackground(Midnight.card)
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Midnight.background)
        .searchable(text: $vm.searchText, prompt: "Search branch, commit, author")
        .refreshable { await state.refreshAll() }
        .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 104) }
    }

    private func statusChip(_ status: DeploymentState?, label: String) -> some View {
        let selected = vm.statusFilter == status
        return Button {
            vm.statusFilter = status
        } label: {
            HStack(spacing: 6) {
                if let status { Circle().fill(status.color).frame(width: 7, height: 7) }
                Text(label).font(.appLabel(13))
            }
            .foregroundStyle(selected ? .white : Midnight.secondary)
            .padding(.horizontal, 14).padding(.vertical, 8)
            .background(Capsule().fill(selected ? Midnight.accent : Midnight.card))
        }
        .buttonStyle(.plain)
    }
}

/// One deployment row — grouped-list row, ≥56pt, status dot + hash.
/// Used by Deployments, Logs (pick a deployment) and Project Detail.
struct DeploymentRow: View {
    let deployment: VercelDeployment
    var body: some View {
        NavigationLink { DeploymentDetailView(deployment: deployment) } label: {
            HStack(spacing: 12) {
                StatusDot(state: deployment.displayState)
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        Text(deployment.name ?? deployment.uid)
                            .font(.appBody(17)).foregroundStyle(Midnight.text).lineLimit(1)
                        Text(shortSha(deployment.commitSha))
                            .font(.monoHash(12)).foregroundStyle(Midnight.secondary)
                    }
                    Text(deployment.commitMessage ?? "")
                        .font(.appBody(14)).foregroundStyle(Midnight.secondary).lineLimit(1)
                    Text("\(deployment.branch ?? "main") · \(deployment.target ?? "") · \(deployment.author ?? "") · \(timeAgo(deployment.createdDate))")
                        .font(.monoBody(11)).foregroundStyle(Midnight.tertiary).lineLimit(1)
                }
                Spacer()
                StatusPill(state: deployment.displayState)
            }
            .frame(minHeight: 56)
        }
        .listRowBackground(Midnight.card)
    }

    private func shortSha(_ sha: String?) -> String {
        guard let sha else { return "—" }
        return String(sha.prefix(7))
    }
}

// Backwards-compatible name used by older views.
typealias DeploymentTile = DeploymentRow
