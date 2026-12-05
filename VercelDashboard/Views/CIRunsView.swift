import SwiftUI

// Concept B · Midnight — Builds (CI runs). NEW in v7.
// Vercat shows CI runs; this app had no equivalent page — deployments
// were the only build list. Vercel has no separate "CI runs" REST
// endpoint: a deployment IS the build run. So this page lists the
// deployments as build runs — status, branch, commit, author, started
// time, and a Retry action on failed runs — and says so, instead of
// inventing a CI system that does not exist.

struct CIRunsView: View {
    @EnvironmentObject var state: AppState
    @StateObject private var vm = DeploymentsViewModel()
    @State private var statusFilter: DeploymentState? = nil

    private var runs: [VercelDeployment] {
        state.deployments
            .filter { run in statusFilter == nil || run.displayState == statusFilter }
            .sorted { ($0.createdAt ?? 0) > ($1.createdAt ?? 0) }
    }

    var body: some View {
        List {
            Section {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        runChip(nil, label: "All runs")
                        ForEach(DeploymentState.allCases, id: \.self) { status in
                            runChip(status, label: status.label)
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            } footer: {
                Text("Build runs are deployments — Vercel has no separate CI-runs endpoint. Each run shows its status, branch, commit and author; failed runs can be retried here.")
            }

            Section("Runs · \(runs.count)") {
                ForEach(runs) { run in
                    VStack(alignment: .leading, spacing: 8) {
                        NavigationLink { DeploymentDetailView(deployment: run) } label: {
                            HStack(spacing: 12) {
                                StatusDot(state: run.displayState)
                                VStack(alignment: .leading, spacing: 3) {
                                    HStack(spacing: 8) {
                                        Text(run.name ?? run.uid)
                                            .font(.appBody(17)).foregroundStyle(Midnight.text).lineLimit(1)
                                        Text(shortSha(run.commitSha))
                                            .font(.monoHash(12)).foregroundStyle(Midnight.secondary)
                                    }
                                    Text("\(run.branch ?? "main") · \(run.commitMessage ?? "")")
                                        .font(.appBody(14)).foregroundStyle(Midnight.secondary).lineLimit(1)
                                    Text("Started \(timeAgo(run.createdDate)) · \(run.author ?? "")")
                                        .font(.monoBody(11)).foregroundStyle(Midnight.tertiary)
                                }
                                Spacer()
                                StatusPill(state: run.displayState)
                            }
                            .frame(minHeight: 56)
                        }
                        .buttonStyle(.plain)
                        if run.displayState == .error {
                            Button {
                                Task { await vm.perform(.retry, on: run, state: state) }
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "arrow.triangle.2.circlepath")
                                    Text("Retry this build").font(.appLabel(13))
                                }
                                .foregroundStyle(Midnight.accent)
                                .frame(minHeight: 44, alignment: .leading)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .listRowBackground(Midnight.card)
                }
                if runs.isEmpty {
                    Text("No runs match this filter.")
                        .font(.appBody(17)).foregroundStyle(Midnight.secondary)
                        .frame(minHeight: 56, alignment: .leading)
                        .listRowBackground(Midnight.card)
                }
            }
            if let message = vm.actionMessage {
                Section {
                    Text(message).font(.appBody(15)).foregroundStyle(Midnight.orange)
                        .listRowBackground(Midnight.card)
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Midnight.background)
        .navigationTitle("Builds")
        .navigationBarTitleDisplayMode(.large)
        .refreshable { await state.refreshAll() }
        .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 104) }
    }

    private func runChip(_ status: DeploymentState?, label: String) -> some View {
        let selected = statusFilter == status
        return Button { statusFilter = status } label: {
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

    private func shortSha(_ sha: String?) -> String {
        guard let sha else { return "—" }
        return String(sha.prefix(7))
    }
}
