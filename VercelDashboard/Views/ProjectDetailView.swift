import SwiftUI

// Concept B · Midnight — Project Detail.
// Large title is the project name. Hero card: visitors + 7-bar chart.
// Segmented sections: Overview · Deploys · Domains · Env Vars · Cron.
// NEW in v7: add a domain (real POST in live mode), edit an env var
// (real PATCH) with reveal + environment filter, and cron "Run now"
// really triggers the endpoint (real GET in live mode) with a computed
// next-run time instead of the bare schedule string.

struct ProjectDetailView: View {
    let project: VercelProject
    @EnvironmentObject var state: AppState
    @StateObject private var vm = ProjectDetailViewModel()
    @State private var tab = 0
    @State private var expandedEnvId: String?
    @State private var revealedEnvId: String?
    @State private var editingEnv: VercelEnvVar?
    @State private var editValue = ""
    @State private var envFilter = "All"

    private var projectDeployments: [VercelDeployment] {
        state.deployments
            .filter { $0.name == project.name }
            .sorted { ($0.createdAt ?? 0) > ($1.createdAt ?? 0) }
    }

    private var filteredEnvVars: [VercelEnvVar] {
        vm.envVars.filter { env in
            envFilter == "All" || (env.target ?? []).contains(envFilter.lowercased())
        }
    }

    private let sectionTabs = ["Overview", "Deploys", "Domains", "Env Vars", "Cron"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                MidnightCard {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            CaptionLabel(text: "Visitors · 24h")
                            Spacer()
                            if let latest = projectDeployments.first {
                                StatusPill(state: latest.displayState)
                            }
                        }
                        Text(formatCount(12_408))
                            .font(.displayTitle(34)).foregroundStyle(Midnight.text)
                        BarChart(values: barChartValues(seed: project.name), color: Midnight.accent)
                        Text("Latest deployment: \(projectDeployments.first?.commitMessage ?? "—")")
                            .font(.appBody(15)).foregroundStyle(Midnight.secondary).lineLimit(1)
                        if let urlString = project.productionURL, let url = URL(string: "https://" + urlString) {
                            Link(destination: url) {
                                Text(urlString).font(.monoHash()).foregroundStyle(Midnight.accent)
                            }
                            .frame(minHeight: 44)
                        }
                        Text("\(project.framework ?? "static") · \(state.isDemoMode ? "Demo data" : "Live")")
                            .font(.appBody(14)).foregroundStyle(Midnight.tertiary)
                    }
                }
                Picker("Section", selection: $tab) {
                    ForEach(Array(sectionTabs.enumerated()), id: \.offset) { index, label in
                        Text(label).tag(index)
                    }
                }
                .pickerStyle(.segmented)
                if tab == 0 { overviewSection }
                if tab == 1 { deploymentsSection }
                if tab == 2 { domainsSection }
                if tab == 3 { envSection }
                if tab == 4 { cronSection }
                if let error = vm.errorMessage {
                    Text(error).font(.appBody(15)).foregroundStyle(Midnight.orange)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .background(Midnight.background)
        .navigationTitle(project.name)
        .navigationBarTitleDisplayMode(.large)
        .sheet(item: $editingEnv) { env in
            NavigationStack {
                Form {
                    Section("Edit \(env.key)") {
                        SecureField("New value", text: $editValue)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                    Section {
                        Button("Save") {
                            Task { await vm.updateEnvVar(env, newValue: editValue, project: project, state: state); editingEnv = nil }
                        }
                        .disabled(editValue.isEmpty)
                        Button("Cancel", role: .cancel) { editingEnv = nil }
                    }
                }
                .navigationTitle(env.key)
                .navigationBarTitleDisplayMode(.inline)
            }
        }
        .task { await vm.load(project: project, state: state) }
    }

    private var overviewSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Latest deployments", trailing: "\(projectDeployments.count)")
            ForEach(Array(projectDeployments.prefix(3))) { deployment in
                NavigationLink { DeploymentDetailView(deployment: deployment) } label: {
                    MidnightCard {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(deployment.name ?? deployment.uid)
                                    .font(.appBody(17)).foregroundStyle(Midnight.text)
                                Spacer()
                                StatusPill(state: deployment.displayState)
                            }
                            Text("\(deployment.branch ?? "main") · \(deployment.commitMessage ?? "")")
                                .font(.appBody(14)).foregroundStyle(Midnight.secondary).lineLimit(1)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
            if projectDeployments.isEmpty {
                Text("No deployments for this project yet.").font(.appBody(17)).foregroundStyle(Midnight.secondary)
            }
            MidnightCard {
                VStack(alignment: .leading, spacing: 6) {
                    CaptionLabel(text: "Domains · \(vm.domains.count)")
                    Text(vm.domains.map(\.name).joined(separator: ", "))
                        .font(.monoBody()).foregroundStyle(Midnight.text)
                }
            }
        }
    }

    private var deploymentsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Deployments", trailing: "\(projectDeployments.count)")
            ForEach(projectDeployments) { deployment in
                NavigationLink { DeploymentDetailView(deployment: deployment) } label: {
                    MidnightCard {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(deployment.name ?? deployment.uid)
                                    .font(.appBody(17)).foregroundStyle(Midnight.text)
                                Spacer()
                                StatusPill(state: deployment.displayState)
                            }
                            Text("\(deployment.branch ?? "main") · \(deployment.commitMessage ?? "")")
                                .font(.appBody(14)).foregroundStyle(Midnight.secondary).lineLimit(1)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
            if projectDeployments.isEmpty {
                Text("No deployments for this project yet.").font(.appBody(17)).foregroundStyle(Midnight.secondary)
            }
        }
    }

    private var domainsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Domains", trailing: "\(vm.domains.count)")
            ForEach(vm.domains) { domain in
                MidnightCard {
                    HStack(spacing: 12) {
                        Image(systemName: domain.verified == true ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(domain.verified == true ? Midnight.green : Midnight.orange)
                            .frame(width: 44, height: 44)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(domain.name).font(.appBody(17)).foregroundStyle(Midnight.text)
                            Text(domain.verified == true ? "Verified" : "Not verified — check DNS")
                                .font(.appBody(14)).foregroundStyle(domain.verified == true ? Midnight.green : Midnight.orange)
                            if let apex = domain.apexName {
                                Text("Apex: \(apex)").font(.monoHash(11)).foregroundStyle(Midnight.tertiary)
                            }
                        }
                        Spacer()
                    }
                }
            }
            if vm.domains.isEmpty { Text("No domains yet for this project.").font(.appBody(17)).foregroundStyle(Midnight.secondary) }
            MidnightCard {
                VStack(alignment: .leading, spacing: 10) {
                    CaptionLabel(text: "Add domain")
                    FlatField {
                        TextField("example.com", text: $vm.newDomainName)
                            .font(.monoBody())
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                    PrimaryButton(title: "Add domain", systemImage: "plus") {
                        Task { await vm.addDomain(project: project, state: state) }
                    }
                    Text("The domain is added to the project via the Vercel API and still needs DNS pointing at Vercel.")
                        .font(.appBody(14)).foregroundStyle(Midnight.secondary)
                }
            }
        }
    }

    private var envSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Environment variables", trailing: "\(vm.envVars.count)")
            Picker("Environment", selection: $envFilter) {
                Text("All").tag("All")
                Text("Production").tag("Production")
                Text("Preview").tag("Preview")
                Text("Development").tag("Development")
            }
            .pickerStyle(.segmented)
            ForEach(filteredEnvVars) { env in
                let expanded = expandedEnvId == env.id
                let revealed = revealedEnvId == env.id
                MidnightCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Button { withAnimation { expandedEnvId = expanded ? nil : env.id } } label: {
                            HStack {
                                Text(env.key).font(.monoBody()).foregroundStyle(Midnight.text)
                                Spacer()
                                Text(expanded ? "Tap to hide" : "Tap to expand")
                                    .font(.appBody(13)).foregroundStyle(Midnight.tertiary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        Text((env.target ?? []).joined(separator: " · ")).font(.appBody(13)).foregroundStyle(Midnight.secondary)
                        if expanded {
                            HStack(spacing: 12) {
                                Text(env.isSecret && !revealed ? "••••••••" : (env.value ?? ""))
                                    .font(.monoBody()).foregroundStyle(Midnight.secondary)
                                    .lineLimit(1)
                                Spacer()
                                if env.isSecret {
                                    Button { revealedEnvId = revealed ? nil : env.id } label: {
                                        Image(systemName: revealed ? "eye.slash" : "eye")
                                            .foregroundStyle(Midnight.accent)
                                    }
                                    .buttonStyle(.plain)
                                    .frame(minWidth: 44, minHeight: 44)
                                }
                                Button { editValue = ""; editingEnv = env } label: {
                                    Image(systemName: "pencil").foregroundStyle(Midnight.accent)
                                }
                                .buttonStyle(.plain)
                                .frame(minWidth: 44, minHeight: 44)
                                Button(role: .destructive) { Task { await vm.deleteEnvVar(env, project: project, state: state) } } label: {
                                    Image(systemName: "trash").foregroundStyle(Midnight.red)
                                }
                                .buttonStyle(.plain)
                                .frame(minWidth: 44, minHeight: 44)
                            }
                        }
                    }
                }
            }
            MidnightCard {
                VStack(alignment: .leading, spacing: 10) {
                    CaptionLabel(text: "Add variable")
                    FlatField {
                        TextField("Key", text: $vm.newEnvKey)
                            .font(.monoBody())
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                    FlatField {
                        SecureField("Value", text: $vm.newEnvValue)
                            .font(.monoBody())
                    }
                    Picker("Target", selection: $vm.newEnvTarget) {
                        Text("production").tag("production")
                        Text("preview").tag("preview")
                        Text("development").tag("development")
                    }.pickerStyle(.segmented)
                    PrimaryButton(title: "Add variable", systemImage: "plus") {
                        Task { await vm.addEnvVar(project: project, state: state) }
                    }
                }
            }
        }
    }

    private var cronSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Cron jobs", trailing: "\(vm.cronJobs.count)")
            ForEach(vm.cronJobs) { job in
                MidnightCard {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            CaptionLabel(text: "Next run")
                            Spacer()
                            if vm.isRunningCron {
                                ProgressView().tint(Midnight.accent)
                            }
                        }
                        Text(CronHelper.nextRunLabel(schedule: job.schedule))
                            .font(.appNumber(22)).foregroundStyle(Midnight.text)
                        Text(job.path).font(.monoBody()).foregroundStyle(Midnight.text).lineLimit(1)
                        Text(job.schedule).font(.monoHash(11)).foregroundStyle(Midnight.secondary)
                        SecondaryButton(title: "Run now") {
                            Task { await vm.runCron(job: job, project: project, state: state) }
                        }
                    }
                }
            }
            if vm.cronJobs.isEmpty { Text("No cron jobs for this project.").font(.appBody(17)).foregroundStyle(Midnight.secondary) }
            if let message = vm.cronRunMessage {
                Text(message).font(.appBody(15)).foregroundStyle(Midnight.orange)
            }
            Text("Cron jobs are listed from the project config — the public API does not list them. “Run now” really triggers the endpoint: a GET against the job's path on the production URL, reporting the HTTP status.")
                .font(.appBody(14)).foregroundStyle(Midnight.secondary)
        }
    }
}
