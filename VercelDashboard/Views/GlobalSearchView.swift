import SwiftUI

// Concept B · Midnight — Global search (the board's glass search
// island on Overview opens this). One search across projects and
// deployments: name, branch, commit message, author, URL.

struct GlobalSearchView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) var dismiss
    @State private var query = ""

    private var matchingProjects: [VercelProject] {
        guard !query.isEmpty else { return [] }
        return state.projects.filter {
            $0.name.localizedCaseInsensitiveContains(query)
            || ($0.productionURL ?? "").localizedCaseInsensitiveContains(query)
        }
    }

    private var matchingDeployments: [VercelDeployment] {
        guard !query.isEmpty else { return [] }
        return state.deployments.filter { d in
            [d.name, d.branch, d.commitMessage, d.author, d.url]
                .compactMap { $0 }.joined(separator: " ")
                .localizedCaseInsensitiveContains(query)
        }
        .sorted { ($0.createdAt ?? 0) > ($1.createdAt ?? 0) }
    }

    var body: some View {
        List {
            if query.isEmpty {
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Search everything").font(.appTitle(17)).foregroundStyle(Midnight.text)
                        Text("Projects by name or domain, deployments by branch, commit, author or URL.")
                            .font(.appBody(15)).foregroundStyle(Midnight.secondary)
                    }
                    .frame(minHeight: 56, alignment: .leading)
                    .listRowBackground(Midnight.card)
                }
            }
            if !matchingProjects.isEmpty {
                Section("Projects · \(matchingProjects.count)") {
                    ForEach(matchingProjects) { project in
                        NavigationLink { ProjectDetailView(project: project) } label: {
                            HStack(spacing: 12) {
                                RowIcon(systemName: "folder", color: Midnight.accent)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(project.name).font(.appBody(17)).foregroundStyle(Midnight.text)
                                    Text(project.productionURL ?? "No domain")
                                        .font(.monoHash(12)).foregroundStyle(Midnight.secondary).lineLimit(1)
                                }
                                Spacer()
                            }
                            .frame(minHeight: 56)
                        }
                        .listRowBackground(Midnight.card)
                    }
                }
            }
            if !matchingDeployments.isEmpty {
                Section("Deployments · \(matchingDeployments.count)") {
                    ForEach(matchingDeployments) { deployment in
                        DeploymentRow(deployment: deployment)
                    }
                }
            }
            if !query.isEmpty && matchingProjects.isEmpty && matchingDeployments.isEmpty {
                Section {
                    Text("Nothing matches “\(query)”.")
                        .font(.appBody(17)).foregroundStyle(Midnight.secondary)
                        .frame(minHeight: 56, alignment: .leading)
                        .listRowBackground(Midnight.card)
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Midnight.background)
        .searchable(text: $query, prompt: "Search projects & deployments")
        .navigationTitle("Search")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") { dismiss() }.frame(minWidth: 44, minHeight: 44)
            }
        }
    }
}
