import SwiftUI

// Concept B · Midnight — Projects.
// Inset grouped list, team switcher as a segmented picker, search via
// the standard .searchable modifier, pinned projects first. Rows are
// ≥56pt with a 32pt icon tile, live dot and production URL. Pin via
// swipe action (no nested button inside the row — that swallowed taps
// in earlier versions).

struct ProjectsView: View {
    @EnvironmentObject var state: AppState
    @StateObject private var vm = ProjectsViewModel()

    private var projects: [VercelProject] { vm.filteredProjects(from: state) }
    private var pinned: [VercelProject] { projects.filter { $0.isPinned } }
    private var unpinned: [VercelProject] { projects.filter { !$0.isPinned } }

    var body: some View {
        List {
            Section {
                Picker("Team", selection: Binding(
                    get: { state.selectedTeam?.id ?? "" },
                    set: { id in
                        if let team = state.teams.first(where: { $0.id == id }) {
                            Task { await state.selectTeam(team) }
                        }
                    }
                )) {
                    ForEach(state.teams, id: \.id) { team in
                        Text(team.displayName).tag(team.id)
                    }
                }
                .pickerStyle(.segmented)
                .listRowBackground(Midnight.card)
            }

            if !pinned.isEmpty {
                Section("Pinned") {
                    ForEach(pinned) { project in projectRow(project) }
                }
            }
            Section(pinned.isEmpty ? "Your projects" : "All projects") {
                ForEach(unpinned) { project in projectRow(project) }
            }
            if projects.isEmpty {
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("No projects match that search.").font(.appBody(17)).foregroundStyle(Midnight.text)
                        Text("Try a different name, or switch teams above.").font(.appBody(15)).foregroundStyle(Midnight.secondary)
                    }
                    .frame(minHeight: 56, alignment: .leading)
                    .listRowBackground(Midnight.card)
                }
            }
            if state.isDemoMode {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        CaptionLabel(text: "Live mode · Free")
                        Text("Connect a token, see your real deploys")
                            .font(.appTitle(20)).foregroundStyle(Midnight.text)
                        Text("Demo mode shows sample projects. Paste a Vercel token to switch to your live account — it stays in the Keychain.")
                            .font(.appBody(15)).foregroundStyle(Midnight.secondary)
                        NavigationLink { ConnectTokenView() } label: {
                            Text("Connect token").font(.appBody(17)).foregroundStyle(Midnight.accent)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .listRowBackground(Midnight.accentSoft)
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Midnight.background)
        .searchable(text: $vm.searchText, prompt: "Search projects")
        .refreshable { await vm.refresh(state: state) }
        .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 104) }
        .task { if state.isDemoMode { state.loadDemo() } }
    }

    private func projectRow(_ project: VercelProject) -> some View {
        NavigationLink { ProjectDetailView(project: project) } label: {
            HStack(spacing: 12) {
                RowIcon(systemName: "folder", color: Midnight.accent)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 8) {
                        Text(project.name)
                            .font(.appBody(17)).foregroundStyle(Midnight.text).lineLimit(1)
                        if project.isPinned {
                            Image(systemName: "pin.fill").font(.system(size: 11)).foregroundStyle(Midnight.accent)
                        }
                    }
                    Text("\(project.framework ?? "static") · \(project.productionURL ?? "No domain")")
                        .font(.monoHash(12)).foregroundStyle(Midnight.secondary).lineLimit(1)
                    if let updated = project.updatedDate {
                        Text("Updated \(timeAgo(updated))").font(.appBody(13)).foregroundStyle(Midnight.tertiary)
                    }
                }
                Spacer()
                LiveDot(color: projectState(for: project).color)
            }
            .frame(minHeight: 56)
        }
        .listRowBackground(Midnight.card)
        .swipeActions(edge: .leading) {
            Button { state.togglePin(project) } label: {
                Label(project.isPinned ? "Unpin" : "Pin", systemImage: "pin")
            }
            .tint(Midnight.accent)
        }
    }

    private func projectState(for project: VercelProject) -> DeploymentState {
        state.deployments.first { $0.name == project.name }?.displayState ?? .ready
    }
}
