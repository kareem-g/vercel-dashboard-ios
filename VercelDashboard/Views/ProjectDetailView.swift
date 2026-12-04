import SwiftUI

struct ProjectDetailView: View {
    let project: VercelProject
    @EnvironmentObject var state: AppState
    @StateObject private var vm = ProjectDetailViewModel()
    @State private var tab = 0

    var body: some View {
        ZStack {
            Glass.background.ignoresSafeArea()
            GridBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(project.name).font(.serifTitle(32)).foregroundStyle(.white)
                    MonoStatusLabel(text: "\(project.framework ?? "static") · \(project.productionURL ?? "")", dot: Glass.green)
                    Picker("Section", selection: $tab) {
                        Text("Domains").tag(0)
                        Text("Env Vars").tag(1)
                        Text("Cron").tag(2)
                    }
                    .pickerStyle(.segmented)
                    if tab == 0 { domainsSection }
                    if tab == 1 { envSection }
                    if tab == 2 { cronSection }
                    if let error = vm.errorMessage {
                        Text(error).font(.system(size: 13, weight: .semibold)).foregroundStyle(Glass.amber)
                    }
                }
                .padding(20)
            }
        }
        .task { await vm.load(project: project, state: state) }
    }

    private var domainsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Domains", trailing: "\(vm.domains.count)")
            ForEach(vm.domains) { domain in
                GlassCard {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(domain.name).font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                            Text(domain.verified == true ? "verified" : "not verified").font(.monoBody()).foregroundStyle(domain.verified == true ? Glass.green : Glass.amber)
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
            SectionHeader(title: "Environment Variables")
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
                    Text("Add variable").font(.monoLabel()).foregroundStyle(Glass.muted)
                    TextField("KEY", text: $vm.newEnvKey).font(.monoBody()).textInputAutocapitalization(.allCharacters)
                    SecureField("Value", text: $vm.newEnvValue).font(.monoBody())
                    Picker("Target", selection: $vm.newEnvTarget) {
                        Text("production").tag("production"); Text("preview").tag("preview"); Text("development").tag("development")
                    }.pickerStyle(.segmented)
                    PinkPillButton(title: "Add variable") { Task { await vm.addEnvVar(project: project, state: state) } }
                }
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
                            Text(job.schedule).font(.monoBody()).foregroundStyle(Glass.muted)
                        }
                        Spacer()
                        GlassPillButton(title: "Run now") { }
                    }
                }
            }
            Text("Cron jobs run on Vercel's schedule. “Run now” triggers the endpoint in live mode; in Demo Mode it is simulated.")
                .font(.system(size: 13)).foregroundStyle(Glass.muted)
        }
    }
}
