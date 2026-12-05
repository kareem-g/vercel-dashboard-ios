import Foundation

enum VercelAPIError: LocalizedError, Equatable {
    case noToken
    case unauthorized
    case forbidden
    case notFound(String)
    case rateLimited
    case server(Int)
    case decoding(String)
    case network(String)
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .noToken: return "No Vercel token saved. Connect with a Personal Access Token or use Demo Mode."
        case .unauthorized: return "That token was rejected by Vercel (401). Check the token and its scopes."
        case .forbidden: return "That token does not have permission for this (403)."
        case .notFound(let what): return "\(what) was not found."
        case .rateLimited: return "Vercel rate-limited this request. Try again in a moment."
        case .server(let code): return "Vercel returned HTTP \(code)."
        case .decoding(let detail): return "Could not read Vercel's response: \(detail)"
        case .network(let detail): return "Network error: \(detail)"
        case .unknown(let detail): return detail
        }
    }
}

/// Async/await client for the Vercel REST API.
/// Base URL is fixed to https://api.vercel.com — the token is sent nowhere else.
actor VercelAPI {
    static let shared = VercelAPI()
    private let baseURL = URL(string: "https://api.vercel.com")!
    private let session: URLSession

    init(session: URLSession = .shared) { self.session = session }

    private func request(path: String, method: String = "GET", teamId: String? = nil, body: Data? = nil, token: String) throws -> URLRequest {
        var components = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false)!
        if let teamId { components.queryItems = [URLQueryItem(name: "teamId", value: teamId)] }
        guard let url = components.url else { throw VercelAPIError.network("Bad URL for \(path)") }
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let body { req.httpBody = body }
        return req
    }

    private func perform<T: Decodable>(_ req: URLRequest, as type: T.Type) async throws -> T {
        let (data, response) = try await session.data(for: req)
        guard let http = response as? HTTPURLResponse else { throw VercelAPIError.network("No HTTP response") }
        switch http.statusCode {
        case 200..<300: break
        case 401: throw VercelAPIError.unauthorized
        case 403: throw VercelAPIError.forbidden
        case 404: throw VercelAPIError.notFound("Resource")
        case 429: throw VercelAPIError.rateLimited
        default: throw VercelAPIError.server(http.statusCode)
        }
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw VercelAPIError.decoding(error.localizedDescription)
        }
    }

    private func performNoBody(_ req: URLRequest) async throws {
        let (_, response) = try await session.data(for: req)
        guard let http = response as? HTTPURLResponse else { throw VercelAPIError.network("No HTTP response") }
        switch http.statusCode {
        case 200..<300: return
        case 401: throw VercelAPIError.unauthorized
        case 403: throw VercelAPIError.forbidden
        case 404: throw VercelAPIError.notFound("Resource")
        case 429: throw VercelAPIError.rateLimited
        default: throw VercelAPIError.server(http.statusCode)
        }
    }

    // MARK: - User & teams
    func currentUser(token: String) async throws -> VercelUser {
        let req = try request(path: "/v2/user", token: token)
        struct Wrap: Decodable { let user: VercelUser }
        return try await perform(req, as: Wrap.self).user
    }

    func teams(token: String) async throws -> [VercelTeam] {
        let req = try request(path: "/v1/teams", token: token)
        struct Wrap: Decodable { let teams: [VercelTeam] }
        return try await perform(req, as: Wrap.self).teams
    }

    // MARK: - Projects
    func projects(token: String, teamId: String?) async throws -> [VercelProject] {
        let req = try request(path: "/v9/projects", teamId: teamId, token: token)
        return try await perform(req, as: ProjectsResponse.self).projects
    }

    func project(id: String, token: String, teamId: String?) async throws -> VercelProject {
        let req = try request(path: "/v9/projects/\(id)", teamId: teamId, token: token)
        return try await perform(req, as: VercelProject.self)
    }

    // MARK: - Deployments
    func deployments(token: String, teamId: String?, projectId: String? = nil, limit: Int = 50) async throws -> [VercelDeployment] {
        var components = URLComponents(url: baseURL.appendingPathComponent("/v6/deployments"), resolvingAgainstBaseURL: false)!
        var items: [URLQueryItem] = [URLQueryItem(name: "limit", value: "\(limit)")]
        if let teamId { items.append(URLQueryItem(name: "teamId", value: teamId)) }
        if let projectId { items.append(URLQueryItem(name: "projectId", value: projectId)) }
        components.queryItems = items
        guard let url = components.url else { throw VercelAPIError.network("Bad deployments URL") }
        var req = URLRequest(url: url)
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        return try await perform(req, as: DeploymentsResponse.self).deployments
    }

    func deployment(id: String, token: String, teamId: String?) async throws -> VercelDeployment {
        let req = try request(path: "/v13/deployments/\(id)", teamId: teamId, token: token)
        return try await perform(req, as: VercelDeployment.self)
    }

    func redeploy(id: String, token: String, teamId: String?) async throws {
        let req = try request(path: "/v13/deployments/\(id)/redeploy", method: "POST", teamId: teamId, token: token)
        try await performNoBody(req)
    }

    func promote(id: String, token: String, teamId: String?) async throws {
        let req = try request(path: "/v13/deployments/\(id)/promote", method: "POST", teamId: teamId, token: token)
        try await performNoBody(req)
    }

    func cancel(id: String, token: String, teamId: String?) async throws {
        let req = try request(path: "/v13/deployments/\(id)", method: "DELETE", teamId: teamId, token: token)
        try await performNoBody(req)
    }

    // MARK: - Logs
    /// Build / deployment events. Vercel streams these; this client fetches
    /// the available events and the view polls while a build is running.
    func deploymentEvents(id: String, token: String, teamId: String?) async throws -> [VercelLogEvent] {
        let req = try request(path: "/v2/deployments/\(id)/events", teamId: teamId, token: token)
        // The events endpoint returns newline-delimited JSON in production;
        // decode as an array when possible and fall back to an empty list.
        let (data, response) = try await session.data(for: req)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw VercelAPIError.server((response as? HTTPURLResponse)?.statusCode ?? 0)
        }
        if let decoded = try? JSONDecoder().decode([VercelLogEvent].self, from: data) { return decoded }
        return parseNDJSON(data)
    }

    private func parseNDJSON(_ data: Data) -> [VercelLogEvent] {
        guard let text = String(data: data, encoding: .utf8) else { return [] }
        var out: [VercelLogEvent] = []
        for line in text.split(separator: "\n") {
            guard let lineData = line.data(using: .utf8),
                  let event = try? JSONDecoder().decode(VercelLogEvent.self, from: lineData) else { continue }
            out.append(event)
        }
        return out
    }

    // MARK: - Domains, env vars, cron
    func domains(projectId: String, token: String, teamId: String?) async throws -> [VercelDomain] {
        let req = try request(path: "/v9/projects/\(projectId)/domains", teamId: teamId, token: token)
        return try await perform(req, as: DomainsResponse.self).domains
    }

    func envVars(projectId: String, token: String, teamId: String?) async throws -> [VercelEnvVar] {
        let req = try request(path: "/v9/projects/\(projectId)/env", teamId: teamId, token: token)
        return try await perform(req, as: EnvResponse.self).envs
    }

    func createEnvVar(projectId: String, key: String, value: String, target: [String], token: String, teamId: String?) async throws {
        let body = try JSONSerialization.data(withJSONObject: ["key": key, "value": value, "type": "encrypted", "target": target])
        let req = try request(path: "/v9/projects/\(projectId)/env", method: "POST", teamId: teamId, body: body, token: token)
        try await performNoBody(req)
    }

    func deleteEnvVar(projectId: String, envId: String, token: String, teamId: String?) async throws {
        let req = try request(path: "/v9/projects/\(projectId)/env/\(envId)", method: "DELETE", teamId: teamId, token: token)
        try await performNoBody(req)
    }

    func updateEnvVar(projectId: String, envId: String, value: String, target: [String], token: String, teamId: String?) async throws {
        let body = try JSONSerialization.data(withJSONObject: ["value": value, "target": target])
        let req = try request(path: "/v9/projects/\(projectId)/env/\(envId)", method: "PATCH", teamId: teamId, body: body, token: token)
        try await performNoBody(req)
    }

    // MARK: - Domains (add)
    func addDomain(projectId: String, name: String, token: String, teamId: String?) async throws {
        let body = try JSONSerialization.data(withJSONObject: ["name": name])
        let req = try request(path: "/v9/projects/\(projectId)/domains", method: "POST", teamId: teamId, body: body, token: token)
        try await performNoBody(req)
    }

    // MARK: - Cron "Run now"
    /// A Vercel cron job is an HTTP endpoint on the deployment. There is
    /// no public REST endpoint that triggers a cron job, so "Run now"
    /// performs a real GET against the job's path on the production URL
    /// and reports the HTTP status it got back. No token is sent — the
    /// endpoint is public, exactly as Vercel invokes it.
    func triggerCronURL(_ urlString: String) async throws -> Int {
        guard let url = URL(string: urlString) else { throw VercelAPIError.network("Bad cron URL") }
        var req = URLRequest(url: url)
        req.httpMethod = "GET"
        req.timeoutInterval = 30
        let (_, response) = try await session.data(for: req)
        guard let http = response as? HTTPURLResponse else { throw VercelAPIError.network("No response from cron endpoint") }
        return http.statusCode
    }

    // MARK: - Usage & analytics (endpoints vary by plan; errors fall back to Demo data in the view models)
    func usage(token: String, teamId: String?) async throws -> VercelUsage {
        let req = try request(path: "/v1/usage", teamId: teamId, token: token)
        return try await perform(req, as: VercelUsage.self)
    }
}
