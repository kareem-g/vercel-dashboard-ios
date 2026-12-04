import SwiftUI

struct DeploymentsView: View {
    @EnvironmentObject var state: AppState
    @StateObject private var vm = DeploymentsViewModel()
    @State private var showFilters = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Deployments", trailing: "\(vm.filteredDeployments(from: state).count) shown")
                HStack {
                    Image(systemName: "magnifyingglass").foregroundStyle(Glass.faint)
                    TextField("Search branch, commit, author", text: $vm.searchText).font(.system(size: 15))
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 16).fill(.white.opacity(0.07)))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Glass.cardBorder, lineWidth: 1))
                Picker("Environment", selection: $vm.environmentFilter) {
                    Text("All").tag("All"); Text("Production").tag("Production"); Text("Preview").tag("Preview")
                }
                .pickerStyle(.segmented)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        statusChip(nil, label: "All statuses")
                        ForEach(DeploymentState.allCases, id: \.self) { s in statusChip(s, label: s.label) }
                    }
                }
                ForEach(vm.filteredDeployments(from: state)) { deployment in
                    DeploymentRow(deployment: deployment) { vm.selectedDeployment = deployment }
                }
                if vm.filteredDeployments(from: state).isEmpty {
                    Text("No deployments match those filters.").foregroundStyle(Glass.muted).padding()
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
        }
        .refreshable { await state.refreshAll() }
        .sheet(item: $vm.selectedDeployment) { d in DeploymentDetailView(deployment: d) }
    }

    private func statusChip(_ s: DeploymentState?, label: String) -> some View {
        Button {
            vm.statusFilter = s
        } label: {
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(vm.statusFilter == s ? .white : Glass.muted)
                .padding(.horizontal, 14).padding(.vertical, 8)
                .background(Capsule().fill(vm.statusFilter == s ? Glass.pink : Color.white.opacity(0.08)))
        }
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
                    Text(deployment.name ?? deployment.uid).font(.system(size: 17, weight: .semibold)).foregroundStyle(.white)
                    Text("\(deployment.branch ?? "main") · \(deployment.commitMessage ?? "")")
                        .font(.system(size: 13)).foregroundStyle(Glass.muted).lineLimit(1)
                    Text("\(deployment.displayState.label) · \(deployment.target ?? "") · \(deployment.author ?? "")")
                        .font(.monoBody(size: 11)).foregroundStyle(Glass.faint)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Glass.faint)
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(.white.opacity(0.06)))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Glass.cardBorder, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}
