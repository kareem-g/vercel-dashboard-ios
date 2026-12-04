import SwiftUI

struct ProjectsView: View {
    @EnvironmentObject var state: AppState
    @StateObject private var vm = ProjectsViewModel()
    @State private var selectedProject: VercelProject?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Your Projects", trailing: "\(vm.filteredProjects(from: state).count) total")
                teamPicker
                searchField
                if let first = vm.filteredProjects(from: state).first {
                    featuredCard(project: first)
                }
                ForEach(vm.filteredProjects(from: state).dropFirst(), id: \.id) { project in
                    projectRow(project)
                }
                if vm.filteredProjects(from: state).isEmpty {
                    Text("No projects match that search.").foregroundStyle(Glass.muted).padding()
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

    private var teamPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(state.teams, id: \.id) { team in
                    Button {
                        Task { await state.selectTeam(team) }
                    } label: {
                        Text(team.displayName)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(state.selectedTeam?.id == team.id ? .white : Glass.muted)
                            .padding(.horizontal, 16).padding(.vertical, 9)
                            .background(Capsule().fill(state.selectedTeam?.id == team.id ? Glass.pink : Color.white.opacity(0.08)))
                    }
                }
            }
        }
    }

    private var searchField: some View {
        HStack {
            Image(systemName: "magnifyingglass").foregroundStyle(Glass.faint)
            TextField("Search projects", text: $vm.searchText)
                .font(.system(size: 15))
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 16).fill(.white.opacity(0.07)))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Glass.cardBorder, lineWidth: 1))
    }

    private func featuredCard(project: VercelProject) -> some View {
        Button { selectedProject = project } label: {
            GlassCard {
                VStack(alignment: .leading, spacing: 14) {
                    TerminalCard(lines: [
                        ("# \(project.name) is ready", Glass.green),
                        ("$ vercel deploy --prod", .white)
                    ])
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(project.name).font(.system(size: 24, weight: .bold)).foregroundStyle(.white)
                            HStack(spacing: 6) {
                                StatusDot(state: .ready)
                                Text("production · \(project.productionURL ?? "—")").font(.monoBody()).foregroundStyle(Glass.muted)
                            }
                        }
                        Spacer()
                        PinkPillButton(title: "Open") { selectedProject = project }
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func projectRow(_ project: VercelProject) -> some View {
        Button { selectedProject = project } label: {
            HStack(spacing: 14) {
                StatusDot(state: .ready)
                VStack(alignment: .leading, spacing: 3) {
                    Text(project.name).font(.system(size: 18, weight: .semibold)).foregroundStyle(.white)
                    Text("\(project.framework ?? "static") · \(project.productionURL ?? "no domain")")
                        .font(.monoBody()).foregroundStyle(Glass.muted)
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
            .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(.white.opacity(0.06)))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Glass.cardBorder, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var promoCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("LIVE MODE · FREE").font(.monoLabel()).foregroundStyle(Glass.pink)
                Text("Connect a token, see your real deploys").font(.system(size: 20, weight: .bold)).foregroundStyle(.white)
                Text("Demo Mode shows sample projects. Paste a Vercel token to switch to your live account — it stays in the Keychain.")
                    .font(.system(size: 14)).foregroundStyle(Glass.muted)
            }
        }
        .background(RoundedRectangle(cornerRadius: 28).fill(Glass.pinkSoft))
    }
}
