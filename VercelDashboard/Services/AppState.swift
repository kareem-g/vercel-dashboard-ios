import Foundation
import SwiftUI

/// Single source of truth for auth, team selection, demo mode, and alerts.
@MainActor
final class AppState: ObservableObject {
    @Published var isDemoMode: Bool = false
    @Published var isConnected: Bool = false
    @Published var teams: [VercelTeam] = []
    @Published var selectedTeam: VercelTeam?
    @Published var projects: [VercelProject] = []
    @Published var deployments: [VercelDeployment] = []
    @Published var alerts: [AlertItem] = []
    @Published var errorMessage: String?
    @Published var isLoading = false

    var token: String? { KeychainStore.loadToken() }
    var activeTeamId: String? { selectedTeam?.id }

    init() {
        if KeychainStore.hasToken {
            isConnected = true
        } else {
            isDemoMode = true
            loadDemo()
        }
    }

    func connect(token: String) async -> Bool {
        guard KeychainStore.saveToken(token) else { return false }
        isConnected = true
        isDemoMode = false
        errorMessage = nil
        await refreshAll()
        return true
    }

    func disconnect() {
        KeychainStore.deleteToken()
        isConnected = false
        isDemoMode = true
        teams = []; projects = []; deployments = []
        loadDemo()
    }

    func enterDemoMode() {
        isDemoMode = true
        isConnected = false
        loadDemo()
    }

    func loadDemo() {
        projects = DemoData.projects
        deployments = DemoData.deployments
        alerts = DemoData.alerts
        teams = DemoData.teams
        selectedTeam = teams.first
    }

    func refreshAll() async {
        guard let token, !isDemoMode else { loadDemo(); return }
        isLoading = true
        defer { isLoading = false }
        do {
            let fetchedTeams = try await VercelAPI.shared.teams(token: token)
            teams = fetchedTeams
            if selectedTeam == nil { selectedTeam = fetchedTeams.first }
            projects = try await VercelAPI.shared.projects(token: token, teamId: activeTeamId)
            deployments = try await VercelAPI.shared.deployments(token: token, teamId: activeTeamId)
            syncAlertsFromDeployments()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// In live mode, alerts are real: the latest deployments become
    /// alert items (failed → "Deploy failed", ready → "Deploy shipped"),
    /// keeping each item's read state across refreshes.
    private func syncAlertsFromDeployments() {
        var items: [AlertItem] = []
        for deployment in deployments.sorted(by: { ($0.createdAt ?? 0) > ($1.createdAt ?? 0) }).prefix(10) {
            let id = "live-\(deployment.uid)"
            let wasRead = alerts.first(where: { $0.id == id })?.isRead ?? false
            let body = "\(deployment.name ?? "") · \(deployment.branch ?? "main") · \(deployment.commitMessage ?? "")"
            switch deployment.displayState {
            case .error:
                items.append(AlertItem(id: id, title: "Deploy failed", body: body, date: deployment.createdDate ?? Date(), kind: .failed, isRead: wasRead))
            case .ready:
                items.append(AlertItem(id: id, title: "Deploy shipped", body: body, date: deployment.createdDate ?? Date(), kind: .shipped, isRead: wasRead))
            default:
                break
            }
        }
        if !items.isEmpty { alerts = items }
    }

    func selectTeam(_ team: VercelTeam) async {
        selectedTeam = team
        await refreshAll()
    }

    func markAlertRead(_ alert: AlertItem) {
        guard let index = alerts.firstIndex(of: alert) else { return }
        alerts[index].isRead = true
    }

    func togglePin(_ project: VercelProject) {
        guard let index = projects.firstIndex(of: project) else { return }
        projects[index].isPinned.toggle()
        projects.sort { ($0.isPinned ? 0 : 1, $0.name) < ($1.isPinned ? 0 : 1, $1.name) }
    }
}
