import Foundation

// MARK: - Vercel API models (Codable, api.vercel.com)

struct VercelTeam: Codable, Identifiable, Hashable {
    let id: String
    let slug: String?
    let name: String?
    var displayName: String { name ?? slug ?? id }
}

struct VercelProject: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let framework: String?
    let updatedAt: Int64?
    let createdAt: Int64?
    var latestDeployments: [VercelDeployment]?
    var targets: [String: VercelTarget]?
    var isPinned: Bool = false

    enum CodingKeys: String, CodingKey {
        case id, name, framework, updatedAt, createdAt, latestDeployments, targets
    }
    var productionURL: String? { targets?["production"]?.alias?.first }
    var updatedDate: Date? { updatedAt.map { Date(timeIntervalSince1970: TimeInterval($0) / 1000) } }
}

struct VercelTarget: Codable, Hashable {
    let alias: [String]?
}

enum DeploymentState: String, Codable, CaseIterable {
    case ready = "READY"
    case building = "BUILDING"
    case queued = "QUEUED"
    case initializing = "INITIALIZING"
    case error = "ERROR"
    case canceled = "CANCELED"
    case unknown = "UNKNOWN"

    // Vercel may return a state this build does not know yet. Fall back to
    // .unknown instead of failing the whole deployments list decode.
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = try container.decode(String.self)
        self = DeploymentState(rawValue: raw) ?? .unknown
    }

    var label: String {
        switch self {
        case .ready: return "Ready"
        case .building: return "Building"
        case .queued: return "Queued"
        case .initializing: return "Initializing"
        case .error: return "Error"
        case .canceled: return "Canceled"
        case .unknown: return "Unknown"
        }
    }
    var colorHex: String {
        switch self {
        case .ready: return "#34D399"
        case .building, .queued, .initializing: return "#FBBF24"
        case .error: return "#F87171"
        case .canceled: return "#9CA3AF"
        case .unknown: return "#9CA3AF"
        }
    }
}

#if canImport(SwiftUI)
import SwiftUI
extension DeploymentState {
    var color: Color {
        switch self {
        case .ready: return Bento.success
        case .building, .queued, .initializing: return Bento.amber
        case .error: return Bento.red
        case .canceled, .unknown: return Color.gray
        }
    }
}
#endif

struct VercelDeployment: Codable, Identifiable, Hashable {
    let uid: String
    let name: String?
    let url: String?
    let state: DeploymentState?
    let target: String?
    let createdAt: Int64?
    let creator: VercelCreator?
    let meta: VercelMeta?
    let inspectorUrl: String?

    var id: String { uid }
    var displayState: DeploymentState { state ?? .unknown }
    var createdDate: Date? { createdAt.map { Date(timeIntervalSince1970: TimeInterval($0) / 1000) } }
    var branch: String? { meta?.githubCommitRef }
    var commitMessage: String? { meta?.githubCommitMessage }
    var commitSha: String? { meta?.githubCommitSha }
    var author: String? { creator?.username ?? creator?.email }
}

struct VercelCreator: Codable, Hashable {
    let uid: String?
    let username: String?
    let email: String?
}

struct VercelMeta: Codable, Hashable {
    let githubCommitRef: String?
    let githubCommitSha: String?
    let githubCommitMessage: String?
    let githubRepo: String?
}

struct VercelDomain: Codable, Identifiable, Hashable {
    let name: String
    let apexName: String?
    let verified: Bool?
    let configuredBy: String?
    var id: String { name }
}

struct VercelEnvVar: Codable, Identifiable, Hashable {
    let id: String
    let key: String
    let value: String?
    let type: String?
    let target: [String]?
    let configurationId: String?
    var isSecret: Bool { type == "encrypted" || type == "secret" }
}

struct VercelCronJob: Codable, Identifiable, Hashable {
    let id: String
    let path: String
    let schedule: String
    var idValue: String { id }
}

struct VercelLogEvent: Codable, Identifiable, Hashable {
    let id: String?
    let type: String?
    let text: String?
    let created: Int64?
    let level: String?
    var date: Date? { created.map { Date(timeIntervalSince1970: TimeInterval($0) / 1000) } }
    var message: String { text ?? "" }
    var displayLevel: String { level ?? type ?? "info" }
}

struct VercelUsage: Codable, Hashable {
    let plan: String
    let periodStart: Date
    let periodEnd: Date
    let includedCreditCents: Int
    let usedCreditCents: Int
    let spendByProduct: [ProductSpend]
    var usedPercent: Double {
        guard includedCreditCents > 0 else { return 0 }
        return min(1, Double(usedCreditCents) / Double(includedCreditCents))
    }
    var usedDollars: Double { Double(usedCreditCents) / 100 }
    var includedDollars: Double { Double(includedCreditCents) / 100 }
}

struct ProductSpend: Codable, Hashable, Identifiable {
    let product: String
    let cents: Int
    var id: String { product }
    var dollars: Double { Double(cents) / 100 }
}

struct AnalyticsPoint: Codable, Hashable, Identifiable {
    let label: String
    let visitors: Int
    var id: String { label }
}

struct AnalyticsRow: Codable, Hashable, Identifiable {
    let label: String
    let value: Int
    var id: String { label }
}

struct AnalyticsSummary: Codable, Hashable {
    let visitors: Int
    let pageviews: Int
    let topPages: [AnalyticsRow]
    let topReferrers: [AnalyticsRow]
    let devices: [AnalyticsRow]

    enum CodingKeys: String, CodingKey { case visitors, pageviews, topPages, topReferrers, devices }
    init(visitors: Int, pageviews: Int, topPages: [AnalyticsRow], topReferrers: [AnalyticsRow], devices: [AnalyticsRow]) {
        self.visitors = visitors; self.pageviews = pageviews
        self.topPages = topPages; self.topReferrers = topReferrers; self.devices = devices
    }
}

struct AlertItem: Codable, Identifiable, Hashable {
    let id: String
    let title: String
    let body: String
    let date: Date
    let kind: AlertKind
    var isRead: Bool = false
    enum AlertKind: String, Codable { case failed, shipped, promoted, domain, info }
}

struct VercelUser: Codable, Hashable {
    let id: String?
    let email: String?
    let username: String?
    let name: String?
}

// Generic list wrappers used by the Vercel API
struct ProjectsResponse: Codable { let projects: [VercelProject]; let pagination: Pagination? }
struct DeploymentsResponse: Codable { let deployments: [VercelDeployment]; let pagination: Pagination? }
struct DomainsResponse: Codable { let domains: [VercelDomain] }
struct EnvResponse: Codable { let envs: [VercelEnvVar] }
struct Pagination: Codable { let count: Int?; let next: Int64?; let prev: Int64? }
