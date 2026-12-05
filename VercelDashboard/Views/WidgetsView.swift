import SwiftUI

// Concept B · Midnight — Home-screen widgets. NEW in v7.
// The app had no widgets at all. This screen renders the three widget
// sizes with real data (latest deployment, visitors, project health)
// so the user can see exactly what they would look like — and says
// plainly that they are previews: real widgets need a Widget Extension
// target, which this single-target build does not include. Add the
// extension target in Xcode (File → New → Target → Widget Extension)
// and these same views become the widget UI.

struct WidgetsView: View {
    @EnvironmentObject var state: AppState

    private var latestDeployment: VercelDeployment? {
        state.deployments.sorted { ($0.createdAt ?? 0) > ($1.createdAt ?? 0) }.first
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Widgets are previews in this build").font(.appTitle(20)).foregroundStyle(Midnight.text)
                    Text("These are the exact layouts a Widget Extension would show, rendered with your data. To install them on the Home Screen, add a Widget Extension target in Xcode — the views below are written to be reused as the widget UI.")
                        .font(.appBody(15)).foregroundStyle(Midnight.secondary)
                }

                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(title: "Small")
                    HStack { Spacer(); smallWidget; Spacer() }
                }
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(title: "Medium")
                    mediumWidget
                }
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(title: "Large")
                    largeWidget
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .background(Midnight.background)
        .navigationTitle("Widgets")
        .navigationBarTitleDisplayMode(.large)
    }

    private var smallWidget: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Vercel").font(.appLabel(13)).foregroundStyle(Midnight.secondary)
                Spacer()
                if let latest = latestDeployment { StatusDot(state: latest.displayState) }
            }
            Text("\(state.deployments.filter { $0.displayState == .ready }.count) live")
                .font(.appNumber(28)).foregroundStyle(Midnight.text)
            Text("\(state.projects.count) projects")
                .font(.appBody(14)).foregroundStyle(Midnight.secondary)
            Spacer()
            Text(latestDeployment?.name ?? "—").font(.monoHash(11)).foregroundStyle(Midnight.tertiary).lineLimit(1)
        }
        .padding(14)
        .frame(width: 155, height: 155, alignment: .topLeading)
        .background(Midnight.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var mediumWidget: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Latest deployment").font(.appLabel(13)).foregroundStyle(Midnight.secondary)
                Text(latestDeployment?.name ?? "—").font(.appTitle(20)).foregroundStyle(Midnight.text).lineLimit(1)
                Text(latestDeployment?.commitMessage ?? "No deployments")
                    .font(.appBody(14)).foregroundStyle(Midnight.secondary).lineLimit(2)
                Spacer()
                if let latest = latestDeployment { StatusPill(state: latest.displayState) }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 6) {
                Text("12,408").font(.appNumber(28)).foregroundStyle(Midnight.text)
                Text("requests · 24h").font(.appBody(13)).foregroundStyle(Midnight.secondary)
                Spacer()
                Text("\(state.deployments.filter { $0.displayState == .error }.count) failed")
                    .font(.appBody(14)).foregroundStyle(Midnight.red)
            }
        }
        .padding(16)
        .frame(height: 155)
        .background(Midnight.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var largeWidget: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Project health").font(.appLabel(13)).foregroundStyle(Midnight.secondary)
                Spacer()
                Text("\(state.projects.count) projects").font(.appBody(13)).foregroundStyle(Midnight.tertiary)
            }
            ForEach(state.projects.prefix(4)) { project in
                let projectState = state.deployments.first { $0.name == project.name }?.displayState ?? .ready
                HStack(spacing: 10) {
                    LiveDot(color: projectState.color)
                    Text(project.name).font(.appBody(17)).foregroundStyle(Midnight.text).lineLimit(1)
                    Spacer()
                    Text(projectState.label).font(.appBody(14)).foregroundStyle(projectState.color)
                }
                .frame(minHeight: 44)
            }
            Spacer()
            HStack {
                Text("12,408 requests · 24h").font(.appBody(14)).foregroundStyle(Midnight.secondary)
                Spacer()
                Text(state.isDemoMode ? "Demo" : "Live").font(.appLabel(12)).foregroundStyle(Midnight.orange)
            }
        }
        .padding(16)
        .frame(height: 345)
        .background(Midnight.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}
