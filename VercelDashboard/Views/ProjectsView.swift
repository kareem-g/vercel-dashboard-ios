import SwiftUI

// Concept C · Bento Ops — Projects.
// Board: "2-column tile grid, live pulse on active. Visual browsing, not
// list scanning." Team switcher chips on top, search, pinned tiles first,
// each tile with a live pulse dot, framework, production URL and pin toggle.

struct ProjectsView: View {
    @EnvironmentObject var state: AppState
    @StateObject private var vm = ProjectsViewModel()
    @State private var selectedProject: VercelProject?

    private var projects: [VercelProject] { vm.filteredProjects(from: state) }
    private var pinned: [VercelProject] { projects.filter { $0.isPinned } }
    private var unpinned: [VercelProject] { projects.filter { !$0.isPinned } }

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Your projects", trailing: "\(projects.count) total")
                teamSwitcher
                SearchField(text: $vm.searchText, placeholder: "Search projects")
                if !pinned.isEmpty {
                    SectionHeader(title: "Pinned")
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(pinned) { project in projectTile(project) }
                    }
                }
                if !unpinned.isEmpty {
                    if !pinned.isEmpty { SectionHeader(title: "All projects") }
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(unpinned) { project in projectTile(project) }
                    }
                }
                if projects.isEmpty {
                    BentoTile {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("No projects match that search.").font(.system(size: 16, weight: .semibold, design: .rounded)).foregroundStyle(Bento.text)
                            Text("Try a different name, or switch teams above.").font(.bentoBody(14)).foregroundStyle(Bento.muted)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                BentoTile(highlighted: true) {
                    VStack(alignment: .leading, spacing: 10) {
                        TileLabel(text: "Live mode · Free", color: Bento.background.opacity(0.7))
                        Text("Connect a token, see your real deploys").font(.bentoTitle(20)).foregroundStyle(Bento.background)
                        Text("Demo mode shows sample projects. Paste a Vercel token to switch to your live account — it stays in the Keychain.")
                            .font(.bentoBody(14)).foregroundStyle(Bento.background.opacity(0.8))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 20)
        }
        .refreshable { await vm.refresh(state: state) }
        .sheet(item: $selectedProject) { project in ProjectDetailView(project: project) }
        .task { if state.isDemoMode { state.loadDemo() } }
    }

    private var teamSwitcher: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(state.teams, id: \.id) { team in
                    let selected = state.selectedTeam?.id == team.id
                    Button {
                        Task { await state.selectTeam(team) }
                    } label: {
                        HStack(spacing: 6) {
                            Circle().fill(selected ? Bento.background : Bento.faint).frame(width: 7, height: 7)
                            Text(team.displayName)
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                        }
                        .foregroundStyle(selected ? Bento.background : Bento.muted)
                        .padding(.horizontal, 16).padding(.vertical, 9)
                        .background(Capsule().fill(selected ? Bento.amber : Bento.surface2))
                        .overlay(Capsule().stroke(selected ? Color.clear : Bento.border, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func projectTile(_ project: VercelProject) -> some View {
        Button { selectedProject = project } label: {
            BentoTile {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        LiveDot(color: projectState(for: project).color)
                        Spacer()
                        Button { state.togglePin(project) } label: {
                            Image(systemName: project.isPinned ? "pin.fill" : "pin")
                                .foregroundStyle(project.isPinned ? Bento.amber : Bento.faint)
                        }
                        .buttonStyle(.plain)
                    }
                    Text(project.name)
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(Bento.text).lineLimit(1)
                    Text(project.framework ?? "static")
                        .font(.monoBody(12)).foregroundStyle(Bento.muted)
                    Text(project.productionURL ?? "No domain")
                        .font(.monoHash(11)).foregroundStyle(Bento.faint).lineLimit(1)
                    if let updated = project.updatedDate {
                        Text("Updated \(timeAgo(updated))").font(.bentoBody(12)).foregroundStyle(Bento.faint)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .buttonStyle(.plain)
    }

    private func projectState(for project: VercelProject) -> DeploymentState {
        state.deployments.first { $0.name == project.name }?.displayState ?? .ready
    }
}
