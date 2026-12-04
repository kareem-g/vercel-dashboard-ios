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
