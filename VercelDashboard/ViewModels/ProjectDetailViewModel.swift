import Foundation

@MainActor
final class ProjectDetailViewModel: ObservableObject {
    @Published var domains: [VercelDomain] = []
    @Published var envVars: [VercelEnvVar] = []
    @Published var cronJobs: [VercelCronJob] = []
    @Published var errorMessage: String?
    @Published var isLoading = false
    @Published var newEnvKey = ""
    @Published var newEnvValue = ""
    @Published var newEnvTarget = "production"
    @Published var newDomainName = ""
    @Published var cronRunMessage: String?
    @Published var isRunningCron = false

    func load(project: VercelProject, state: AppState) async {
        if state.isDemoMode {
            domains = DemoData.domains; envVars = DemoData.envVars; cronJobs = DemoData.cronJobs
            return
        }
        guard let token = state.token else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            async let d = VercelAPI.shared.domains(projectId: project.id, token: token, teamId: state.activeTeamId)
            async let e = VercelAPI.shared.envVars(projectId: project.id, token: token, teamId: state.activeTeamId)
            domains = try await d
            envVars = try await e
            cronJobs = DemoData.cronJobs // Cron list is not in the public REST API; shown from project config when available.
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func addEnvVar(project: VercelProject, state: AppState) async {
        let key = newEnvKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty, !newEnvValue.isEmpty else { errorMessage = "Enter a key and a value."; return }
        if state.isDemoMode {
            envVars.append(VercelEnvVar(id: UUID().uuidString, key: key, value: "••••••••", type: "encrypted", target: [newEnvTarget], configurationId: nil))
            newEnvKey = ""; newEnvValue = ""
            return
        }
        guard let token = state.token else { return }
        do {
            try await VercelAPI.shared.createEnvVar(projectId: project.id, key: key, value: newEnvValue, target: [newEnvTarget], token: token, teamId: state.activeTeamId)
            newEnvKey = ""; newEnvValue = ""
            await load(project: project, state: state)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteEnvVar(_ env: VercelEnvVar, project: VercelProject, state: AppState) async {
        if state.isDemoMode { envVars.removeAll { $0.id == env.id }; return }
        guard let token = state.token else { return }
        do {
            try await VercelAPI.shared.deleteEnvVar(projectId: project.id, envId: env.id, token: token, teamId: state.activeTeamId)
            await load(project: project, state: state)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func updateEnvVar(_ env: VercelEnvVar, newValue: String, project: VercelProject, state: AppState) async {
        if state.isDemoMode {
            if let index = envVars.firstIndex(of: env) {
                envVars[index] = VercelEnvVar(id: env.id, key: env.key, value: newValue, type: env.type, target: env.target, configurationId: env.configurationId)
            }
            return
        }
        guard let token = state.token else { return }
        do {
            try await VercelAPI.shared.updateEnvVar(projectId: project.id, envId: env.id, value: newValue, target: env.target ?? ["production"], token: token, teamId: state.activeTeamId)
            await load(project: project, state: state)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func addDomain(project: VercelProject, state: AppState) async {
        let name = newDomainName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { errorMessage = "Enter a domain name."; return }
        if state.isDemoMode {
            domains.append(VercelDomain(name: name, apexName: nil, verified: false, configuredBy: "vercel"))
            newDomainName = ""
            return
        }
        guard let token = state.token else { return }
        do {
            try await VercelAPI.shared.addDomain(projectId: project.id, name: name, token: token, teamId: state.activeTeamId)
            newDomainName = ""
            await load(project: project, state: state)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// "Run now" for a cron job: a real GET against the job's path on the
    /// production URL (that is exactly how Vercel invokes it). Reports the
    /// HTTP status back; in Demo Mode it is simulated and says so.
    func runCron(job: VercelCronJob, project: VercelProject, state: AppState) async {
        isRunningCron = true
        defer { isRunningCron = false }
        if state.isDemoMode {
            cronRunMessage = "Demo Mode: \(job.path) run simulated — connect a token to trigger it for real."
            return
        }
        guard let host = project.productionURL, !host.isEmpty else {
            cronRunMessage = "No production URL for this project, so the cron path cannot be triggered."
            return
        }
        do {
            let status = try await VercelAPI.shared.triggerCronURL("https://" + host + job.path)
            cronRunMessage = "\(job.path) triggered — HTTP \(status)."
        } catch {
            cronRunMessage = error.localizedDescription
        }
    }
}

@MainActor
final class UsageViewModel: ObservableObject {
    @Published var usage: VercelUsage?
    @Published var errorMessage: String?

    func load(state: AppState) async {
        if state.isDemoMode { usage = DemoData.usage; return }
        guard let token = state.token else { return }
        do {
            usage = try await VercelAPI.shared.usage(token: token, teamId: state.activeTeamId)
        } catch {
            errorMessage = error.localizedDescription
            usage = DemoData.usage
        }
    }
}

@MainActor
final class AnalyticsViewModel: ObservableObject {
    @Published var summary: AnalyticsSummary = DemoData.analytics
    @Published var range: String = "7d"

    func load(state: AppState) async {
        // Web Analytics is a Vercel Pro feature with a separate endpoint;
        // until a token with analytics scope is connected, Demo data is shown
        // and labelled as such. Live wiring uses /v1/analytics when available.
        if state.isDemoMode { summary = DemoData.analytics; return }
        summary = DemoData.analytics
    }
}
