import SwiftUI

// Concept A · Projects — dashboard-style project list.
// Team switcher chips on top, search, pinned projects first, each row with
// a live status dot, framework, production URL in mono, and a pin toggle.

struct ProjectsView: View {
    @EnvironmentObject var state: AppState
    @StateObject private var vm = ProjectsViewModel()
    @State private var selectedProject: VercelProject?

    private var projects: [VercelProject] { vm.filteredProjects(from: state) }
    private var pinned: [VercelProject] { projects.filter { $0.isPinned } }
    private var unpinned: [VercelProject] { projects.filter { !$0.isPinned } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Your Projects", trailing: "\(projects.count) total")
                teamSwitcher
                SearchField(text: $vm.searchText, placeholder: "Search projects")
                if !pinned.isEmpty {
                    SectionHeader(title: "Pinned")
                    ForEach(pinned) { project in projectRow(project) }
                }
                if !unpinned.isEmpty {
                    if !pinned.isEmpty { SectionHeader(title: "All projects") }
                    ForEach(unpinned) { project in projectRow(project) }
                }
                if projects.isEmpty {
                    emptyState
                }
                promoCard
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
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
                            Circle().fill(selected ? Glass.pink : Glass.faint).frame(width: 7, height: 7)
                            Text(team.displayName)
                                .font(.system(size: 14, weight: .semibold))
                        }
                        .foregroundStyle(selected ? .white : Glass.muted)
                        .padding(.horizontal, 16).padding(.vertical, 9)
                        .background(Capsule().fill(selected ? Glass.pink : Color.white.opacity(0.08)))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func projectRow(_ project: VercelProject) -> some View {
        Button { selectedProject = project } label: {
            HStack(spacing: 14) {
                StatusDot(state: projectState(for: project))
                VStack(alignment: .leading, spacing: 3) {
                    Text(project.name).font(.system(size: 18, weight: .semibold)).foregroundStyle(.white)
                    Text("\(project.framework ?? "static") · \(project.productionURL ?? "no domain")")
                        .font(.monoBody(12)).foregroundStyle(Glass.muted).lineLimit(1)
                    if let updated = project.updatedDate {
                        Text("Updated \(timeAgo(updated))").font(.monoBody(11)).foregroundStyle(Glass.faint)
                    }
                }
                Spacer()
                Button { state.togglePin(project) } label: {
                    Image(systemName: project.isPinned ? "pin.fill" : "pin")
                        .foregroundStyle(project.isPinned ? Glass.pink : Glass.faint)
                }
                .buttonStyle(.plain)
                Image(systemName: "chevron.right").foregroundStyle(Glass.faint)
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Glass.card))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Glass.cardBorder, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var emptyState: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("No projects match that search.").font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                Text("Try a different name, or switch teams above.").font(.system(size: 14)).foregroundStyle(Glass.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var promoCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("LIVE MODE · FREE").font(.monoLabel()).foregroundStyle(Glass.pink)
                Text("Connect a token, see your real deploys").font(.system(size: 20, weight: .bold)).foregroundStyle(.white)
                Text("Demo Mode shows sample projects. Paste a Vercel token to switch to your live account — it stays in the Keychain.")
                    .font(.system(size: 14)).foregroundStyle(Glass.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(RoundedRectangle(cornerRadius: 20).fill(Glass.pinkSoft))
    }

    private func projectState(for project: VercelProject) -> DeploymentState {
        state.deployments.first { $0.name == project.name }?.displayState ?? .ready
    }
}
