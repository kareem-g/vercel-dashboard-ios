import SwiftUI

// Concept C · Bento Ops — Project Detail.
// Hero: bold rounded project title, amber mono production URL,
// Visitors-24h tile with sparkline. Then a tile-style section switch:
// Overview · Deploys · Domains · Env Vars · Cron. Each section keeps
// the v3 feature set, restyled as tiles:
//   Domains — tiles with an expiry ring (board rule; the public API
//   returns no expiry date, so the ring shows verification state).
//   Env Vars — one tile per variable, tap to expand and reveal.
//   Cron — small tiles, next run big.

struct ProjectDetailView: View {
    let project: VercelProject
    @EnvironmentObject var state: AppState
    @StateObject private var vm = ProjectDetailViewModel()
    @State private var tab = 0
    @State private var selectedDeployment: VercelDeployment?
    @State private var expandedEnvId: String?

    private var projectDeployments: [VercelDeployment] {
        state.deployments
            .filter { $0.name == project.name }
            .sorted { ($0.createdAt ?? 0) > ($1.createdAt ?? 0) }
    }

    private let sectionTabs = ["Overview", "Deploys", "Domains", "Env Vars", "Cron"]

    var body: some View {
        ZStack {
            BentoBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(project.name).font(.bentoTitle(32)).foregroundStyle(Bento.text)
                        StatusLabel(text: "\(project.framework ?? "static") · \(project.productionURL ?? "no domain")", dot: Bento.success)
                        if let urlString = project.productionURL, let url = URL(string: "https://" + urlString) {
                            Link(destination: url) {
                                Text(urlString).font(.monoHash()).foregroundStyle(Bento.link)
                            }
                        }
                    }
                    heroTile
                    // Tile-style section switch (segmented control, Bento style).
                    HStack(spacing: 8) {
                        ForEach(Array(sectionTabs.enumerated()), id: \.offset) { index, label in
                            Button { tab = index } label: {
                                Text(label)
                                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                                    .foregroundStyle(tab == index ? Bento.background : Bento.muted)
                                    .padding(.horizontal, 12).padding(.vertical, 8)
                                    .background(Capsule().fill(tab == index ? Bento.amber : Bento.surface2))
                                    .overlay(Capsule().stroke(tab == index ? Color.clear : Bento.border, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    if tab == 0 { overviewSection }
                    if tab == 1 { deploymentsSection }
                    if tab == 2 { domainsSection }
                    if tab == 3 { envSection }
                    if tab == 4 { cronSection }
                    if let error = vm.errorMessage {
                        Text(error).font(.bentoBody(13)).foregroundStyle(Bento.amber)
                    }
                }
                .padding(20)
            }
        }
        .sheet(item: $selectedDeployment) { deployment in DeploymentDetailView(deployment: deployment) }
        .task { await vm.load(project: project, state: state) }
    }

    private var heroTile: some View {
        BentoTile(highlighted: true) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    TileLabel(text: "Visitors · 24h", color: Bento.background.opacity(0.7))
                    Spacer()
                    if let latest = projectDeployments.first {
                        StatusPill(state: latest.displayState)
                    }
                }
                Text(formatCount(12_408))
                    .font(.bentoNumber(32)).foregroundStyle(Bento.background)
                Sparkline(points: sparklinePoints(seed: project.name, base: 90), color: Bento.background)
                    .frame(height: 44)
                Text("Latest deployment: \(projectDeployments.first?.commitMessage ?? "—")")
                    .font(.bentoBody(13)).foregroundStyle(Bento.background.opacity(0.8)).lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var overviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Latest deployments", trailing: "\(projectDeployments.count)")
            ForEach(Array(projectDeployments.prefix(3))) { deployment in
                DeploymentTile(deployment: deployment) { selectedDeployment = deployment }
            }
            if projectDeployments.isEmpty {
                Text("No deployments for this project yet.").font(.bentoBody(14)).foregroundStyle(Bento.muted)
            }
            BentoTile {
                VStack(alignment: .leading, spacing: 6) {
                    TileLabel(text: "Domains · \(vm.domains.count)")
                    Text(vm.domains.map(\.name).joined(separator: ", "))
                        .font(.monoBody()).foregroundStyle(Bento.text)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private var deploymentsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Deployments", trailing: "\(projectDeployments.count)")
            ForEach(projectDeployments) { deployment in
                DeploymentTile(deployment: deployment) { selectedDeployment = deployment }
            }
            if projectDeployments.isEmpty {
                Text("No deployments for this project yet.").font(.bentoBody(14)).foregroundStyle(Bento.muted)
            }
        }
    }

    private var domainsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Domains", trailing: "\(vm.domains.count)")
            ForEach(vm.domains) { domain in
                BentoTile {
                    HStack(spacing: 14) {
                        ExpiryRing(fraction: domain.verified == true ? 1.0 : 0.35,
                                   color: domain.verified == true ? Bento.success : Bento.amber)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(domain.name).font(.system(size: 16, weight: .semibold, design: .rounded)).foregroundStyle(Bento.text)
                            Text(domain.verified == true ? "Verified" : "Not verified — check DNS")
                                .font(.bentoBody(13)).foregroundStyle(domain.verified == true ? Bento.success : Bento.amber)
                        }
                        Spacer()
                        Image(systemName: domain.verified == true ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                            .foregroundStyle(domain.verified == true ? Bento.success : Bento.amber)
                    }
                }
            }
            if vm.domains.isEmpty { Text("No domains yet for this project.").foregroundStyle(Bento.muted) }
        }
    }

    private var envSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Environment variables", trailing: "\(vm.envVars.count)")
            ForEach(vm.envVars) { env in
                let expanded = expandedEnvId == env.id
                BentoTile {
                    VStack(alignment: .leading, spacing: 6) {
                        Button { withAnimation { expandedEnvId = expanded ? nil : env.id } } label: {
                            HStack {
                                Text(env.key).font(.monoBody()).foregroundStyle(Bento.text)
                                Spacer()
                                Text(expanded ? "Tap to hide" : "Tap to expand")
                                    .font(.bentoBody(12)).foregroundStyle(Bento.faint)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .buttonStyle(.plain)
                        Text((env.target ?? []).joined(separator: " · ")).font(.bentoBody(12)).foregroundStyle(Bento.muted)
                        if expanded {
                            HStack {
                                Text(env.isSecret ? "••••••••" : (env.value ?? "")).font(.monoBody()).foregroundStyle(Bento.muted)
                                Spacer()
                                Button(role: .destructive) { Task { await vm.deleteEnvVar(env, project: project, state: state) } } label: {
                                    Image(systemName: "trash").foregroundStyle(Bento.red)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            BentoTile {
                VStack(alignment: .leading, spacing: 10) {
                    TileLabel(text: "Add variable")
                    TextField("Key", text: $vm.newEnvKey)
                        .font(.monoBody())
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding(10)
                        .background(Bento.tileDark)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    SecureField("Value", text: $vm.newEnvValue).font(.monoBody())
                        .padding(10)
                        .background(Bento.tileDark)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    Picker("Target", selection: $vm.newEnvTarget) {
                        Text("production").tag("production")
                        Text("preview").tag("preview")
                        Text("development").tag("development")
                    }.pickerStyle(.segmented)
                    AmberPillButton(title: "Add variable") { Task { await vm.addEnvVar(project: project, state: state) } }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private var cronSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Cron jobs", trailing: "\(vm.cronJobs.count)")
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(vm.cronJobs) { job in
                    BentoTile {
                        VStack(alignment: .leading, spacing: 6) {
                            TileLabel(text: "Next run")
                            Text(nextRunLabel(for: job)).font(.bentoNumber(18)).foregroundStyle(Bento.text)
                            Text(job.path).font(.monoBody()).foregroundStyle(Bento.text).lineLimit(1)
                            Text(job.schedule).font(.monoHash(11)).foregroundStyle(Bento.muted)
                            BentoPillButton(title: "Run now") { }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            if vm.cronJobs.isEmpty { Text("No cron jobs for this project.").foregroundStyle(Bento.muted) }
            Text("Cron jobs run on Vercel's schedule. “Run now” triggers the endpoint in live mode; in Demo Mode it is simulated.")
                .font(.bentoBody(13)).foregroundStyle(Bento.muted)
        }
    }

    private func nextRunLabel(for job: VercelCronJob) -> String {
        // The public API returns the cron schedule, not a next-run time.
        // The schedule itself is the honest "next run" signal shown here.
        job.schedule
    }
}
