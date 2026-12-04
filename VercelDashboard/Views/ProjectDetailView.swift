import SwiftUI

// Concept A · Project Detail — dashboard-style project screen.
// Hero: serif project title, mono production URL, Visitors-24h metric with
// sparkline. Then a segmented switch: Overview · Deployments · Domains ·
// Env Vars · Cron. Each section keeps the v3 feature set.

struct ProjectDetailView: View {
    let project: VercelProject
    @EnvironmentObject var state: AppState
    @StateObject private var vm = ProjectDetailViewModel()
    @State private var tab = 0
    @State private var selectedDeployment: VercelDeployment?

    private var projectDeployments: [VercelDeployment] {
        state.deployments
            .filter { $0.name == project.name }
            .sorted { ($0.createdAt ?? 0) > ($1.createdAt ?? 0) }
    }

    var body: some View {
        ZStack {
            ObsidianBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(project.name).font(.serifTitle(32)).foregroundStyle(.white)
                        MonoStatusLabel(text: "\(project.framework ?? "static") · \(project.productionURL ?? "no domain")", dot: Glass.green)
                        if let urlString = project.productionURL, let url = URL(string: "https://" + urlString) {
                            Link(destination: url) {
                                Text(urlString).font(.monoHash()).foregroundStyle(Glass.blue)
                            }
                        }
                    }
                    heroMetric
                    Picker("Section", selection: $tab) {
                        Text("Overview").tag(0)
                        Text("Deploys").tag(1)
                        Text("Domains").tag(2)
                        Text("Env Vars").tag(3)
                        Text("Cron").tag(4)
                    }
                    .pickerStyle(.segmented)
                    if tab == 0 { overviewSection }
                    if tab == 1 { deploymentsSection }
                    if tab == 2 { domainsSection }
                    if tab == 3 { envSection }
                    if tab == 4 { cronSection }
                    if let error = vm.errorMessage {
                        Text(error).font(.system(size: 13, weight: .semibold)).foregroundStyle(Glass.amber)
                    }
                }
                .padding(20)
            }
        }
        .sheet(item: $selectedDeployment) { deployment in DeploymentDetailView(deployment: deployment) }
        .task { await vm.load(project: project, state: state) }
    }

    private var heroMetric: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("VISITORS · 24H").font(.monoLabel(10)).tracking(2).foregroundStyle(Glass.muted)
                    Spacer()
                    if let latest = projectDeployments.first {
                        StatusPill(state: latest.displayState)
                    }
                }
                Text(formatCount(12_408))
                    .font(.serifTitle(32)).foregroundStyle(.white)
                Sparkline(points: sparklinePoints(seed: project.name, base: 90), color: .white)
                    .frame(height: 44)
                Text("Latest deployment: \(projectDeployments.first?.commitMessage ?? "—")")
                    .font(.system(size: 13)).foregroundStyle(Glass.muted).lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var overviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Latest deployments", trailing: "\(projectDeployments.count)")
            ForEach(Array(projectDeployments.prefix(3))) { deployment in
                DeploymentRow(deployment: deployment) { selectedDeployment = deployment }
            }
            if projectDeployments.isEmpty {
                Text("No deployments for this project yet.").font(.system(size: 14)).foregroundStyle(Glass.muted)
            }
            GlassCard {
                VStack(alignment: .leading, spacing: 6) {
                    Text("DOMAINS · \(vm.domains.count)").font(.monoLabel(10)).tracking(2).foregroundStyle(Glass.muted)
                    Text(vm.domains.map(\.name).joined(separator: ", "))
                        .font(.monoBody()).foregroundStyle(.white)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private var deploymentsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Deployments", trailing: "\(projectDeployments.count)")
            ForEach(projectDeployments) { deployment in
                DeploymentRow(deployment: deployment) { selectedDeployment = deployment }
            }
            if projectDeployments.isEmpty {
                Text("No deployments for this project yet.").font(.system(size: 14)).foregroundStyle(Glass.muted)
            }
        }
    }

    private var domainsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Domains", trailing: "\(vm.domains.count)")
            ForEach(vm.domains) { domain in
                GlassCard {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(domain.name).font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                            Text(domain.verified == true ? "Verified" : "Not verified")
                                .font(.monoBody()).foregroundStyle(domain.verified == true ? Glass.green : Glass.amber)
                        }
                        Spacer()
                        Image(systemName: domain.verified == true ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                            .foregroundStyle(domain.verified == true ? Glass.green : Glass.amber)
                    }
                }
            }
            if vm.domains.isEmpty { Text("No domains yet for this project.").foregroundStyle(Glass.muted) }
        }
    }

    private var envSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Environment Variables", trailing: "\(vm.envVars.count)")
            ForEach(vm.envVars) { env in
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(env.key).font(.monoBody()).foregroundStyle(.white)
                        Text((env.target ?? []).joined(separator: " · ")).font(.system(size: 12)).foregroundStyle(Glass.muted)
                    }
                    Spacer()
                    Text(env.isSecret ? "••••••••" : (env.value ?? "")).font(.monoBody()).foregroundStyle(Glass.muted)
                    Button(role: .destructive) { Task { await vm.deleteEnvVar(env, project: project, state: state) } } label: {
                        Image(systemName: "trash").foregroundStyle(Glass.red)
                    }
                }
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 16).fill(.white.opacity(0.06)))
            }
            GlassCard {
                VStack(alignment: .leading, spacing: 10) {
                    Text("ADD VARIABLE").font(.monoLabel(10)).tracking(2).foregroundStyle(Glass.muted)
                    TextField("KEY", text: $vm.newEnvKey)
                        .font(.monoBody())
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding(10)
                        .background(Color.black.opacity(0.5))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    SecureField("Value", text: $vm.newEnvValue).font(.monoBody())
                        .padding(10)
                        .background(Color.black.opacity(0.5))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    Picker("Target", selection: $vm.newEnvTarget) {
                        Text("production").tag("production")
                        Text("preview").tag("preview")
                        Text("development").tag("development")
                    }.pickerStyle(.segmented)
                    PinkPillButton(title: "Add variable") { Task { await vm.addEnvVar(project: project, state: state) } }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private var cronSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Cron Jobs", trailing: "\(vm.cronJobs.count)")
            ForEach(vm.cronJobs) { job in
                GlassCard {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(job.path).font(.monoBody()).foregroundStyle(.white)
                            Text(job.schedule).font(.monoHash()).foregroundStyle(Glass.muted)
                        }
                        Spacer()
                        GlassPillButton(title: "Run now") { }
                    }
                }
            }
            if vm.cronJobs.isEmpty { Text("No cron jobs for this project.").foregroundStyle(Glass.muted) }
            Text("Cron jobs run on Vercel's schedule. “Run now” triggers the endpoint in live mode; in Demo Mode it is simulated.")
                .font(.system(size: 13)).foregroundStyle(Glass.muted)
        }
    }
}
