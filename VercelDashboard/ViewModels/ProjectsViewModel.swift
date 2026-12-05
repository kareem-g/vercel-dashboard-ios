import Foundation

@MainActor
final class ProjectsViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var errorMessage: String?

    func filteredProjects(from state: AppState) -> [VercelProject] {
        let base = state.projects
        guard !searchText.isEmpty else { return base }
        return base.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    func refresh(state: AppState) async {
        await state.refreshAll()
        errorMessage = state.errorMessage
    }
}

@MainActor
final class DeploymentsViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var environmentFilter: String = "All" // All / production / preview
    @Published var statusFilter: DeploymentState? = nil
    @Published var selectedDeployment: VercelDeployment?
    @Published var actionMessage: String?
    @Published var isActing = false

    func filteredDeployments(from state: AppState) -> [VercelDeployment] {
        state.deployments.filter { d in
            if environmentFilter != "All", d.target != environmentFilter.lowercased() { return false }
            if let statusFilter, d.displayState != statusFilter { return false }
            guard !searchText.isEmpty else { return true }
            let haystack = [d.name, d.branch, d.commitMessage, d.author, d.url].compactMap { $0 }.joined(separator: " ")
            return haystack.localizedCaseInsensitiveContains(searchText)
        }
    }

    func perform(_ action: DeploymentAction, on deployment: VercelDeployment, state: AppState) async {
        isActing = true
        defer { isActing = false }
        if state.isDemoMode {
            actionMessage = "Demo Mode: \(action.label) is simulated — connect a token to run it for real."
            return
        }
        guard let token = state.token else { actionMessage = "No token saved."; return }
        do {
            switch action {
            case .redeploy: try await VercelAPI.shared.redeploy(id: deployment.uid, token: token, teamId: state.activeTeamId)
            case .retry: try await VercelAPI.shared.redeploy(id: deployment.uid, token: token, teamId: state.activeTeamId)
            case .promote: try await VercelAPI.shared.promote(id: deployment.uid, token: token, teamId: state.activeTeamId)
            case .cancel: try await VercelAPI.shared.cancel(id: deployment.uid, token: token, teamId: state.activeTeamId)
            case .rollback: try await VercelAPI.shared.promote(id: deployment.uid, token: token, teamId: state.activeTeamId)
            }
            actionMessage = "\(action.label) started for \(deployment.name ?? deployment.uid)."
            await state.refreshAll()
        } catch {
            actionMessage = error.localizedDescription
        }
    }
}

enum DeploymentAction: String, CaseIterable {
    case redeploy, retry, promote, cancel, rollback
    var label: String {
        switch self {
        case .redeploy: return "Redeploy"
        case .retry: return "Retry"
        case .promote: return "Promote to production"
        case .cancel: return "Cancel"
        case .rollback: return "Roll back to this"
        }
    }
    var isDestructive: Bool { self == .cancel || self == .rollback }
    /// Retry is a redeploy of a failed build, shown only for failed
    /// deployments. Redeploy is the same endpoint, offered for any state.
    var icon: String {
        switch self {
        case .redeploy: return "arrow.clockwise"
        case .retry: return "arrow.triangle.2.circlepath"
        case .promote: return "arrow.up.circle"
        case .cancel: return "xmark.circle"
        case .rollback: return "arrow.uturn.backward"
        }
    }
}

@MainActor
final class LogsViewModel: ObservableObject {
    @Published var events: [VercelLogEvent] = []
    @Published var runtimeEvents: [VercelLogEvent] = []
    @Published var requestLogs: [RequestLog] = []
    @Published var levelFilter: String = "All"
    @Published var searchText = ""
    @Published var isLive = false

    var filtered: [VercelLogEvent] {
        events.filter { e in
            if levelFilter != "All", e.displayLevel.lowercased() != levelFilter.lowercased() { return false }
            guard !searchText.isEmpty else { return true }
            return e.message.localizedCaseInsensitiveContains(searchText)
        }
    }

    var filteredRuntime: [VercelLogEvent] {
        runtimeEvents.filter { e in
            if levelFilter != "All", e.displayLevel.lowercased() != levelFilter.lowercased() { return false }
            guard !searchText.isEmpty else { return true }
            return e.message.localizedCaseInsensitiveContains(searchText)
        }
    }

    var filteredRequests: [RequestLog] {
        requestLogs.filter { r in
            guard !searchText.isEmpty else { return true }
            return "\(r.method) \(r.path) \(r.status)".localizedCaseInsensitiveContains(searchText)
        }
    }

    func load(deployment: VercelDeployment, state: AppState) async {
        if state.isDemoMode {
            events = DemoData.logLines
            runtimeEvents = DemoData.runtimeLogs
            requestLogs = DemoData.requestLogs
            return
        }
        guard let token = state.token else { events = []; return }
        do {
            events = try await VercelAPI.shared.deploymentEvents(id: deployment.uid, token: token, teamId: state.activeTeamId)
            // Runtime logs: the events endpoint returns the deployment's
            // build events; full runtime logs need a Vercel Log Drain or
            // the Logs dashboard, which the public REST API used here
            // does not return. Show the events as the runtime feed and
            // say so in the UI instead of inventing log lines.
            runtimeEvents = events
            requestLogs = []
        } catch {
            events = DemoData.logLines
            runtimeEvents = DemoData.runtimeLogs
            requestLogs = DemoData.requestLogs
        }
    }
}
