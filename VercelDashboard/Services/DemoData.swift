import Foundation

/// Realistic sample data so every screen works with no token.
/// Clearly labelled DEMO in the UI; never presented as live Vercel data.
enum DemoData {
    static let teams: [VercelTeam] = [
        VercelTeam(id: "team_demo_acme", slug: "acme", name: "Acme"),
        VercelTeam(id: "team_demo_personal", slug: "personal", name: "Personal")
    ]

    static let projects: [VercelProject] = [
        VercelProject(id: "prj_storefront", name: "storefront", framework: "nextjs",
                      updatedAt: 1_764_800_000_000, createdAt: 1_730_000_000_000,
                      latestDeployments: nil, targets: ["production": VercelTarget(alias: ["storefront.acme.dev"])]),
        VercelProject(id: "prj_blog", name: "blog", framework: "astro",
                      updatedAt: 1_764_700_000_000, createdAt: 1_720_000_000_000,
                      latestDeployments: nil, targets: ["production": VercelTarget(alias: ["blog.acme.dev"])]),
        VercelProject(id: "prj_docs", name: "docs", framework: "nextjs",
                      updatedAt: 1_764_600_000_000, createdAt: 1_710_000_000_000,
                      latestDeployments: nil, targets: ["production": VercelTarget(alias: ["docs.acme.dev"])]),
        VercelProject(id: "prj_api", name: "api", framework: nil,
                      updatedAt: 1_764_500_000_000, createdAt: 1_700_000_000_000,
                      latestDeployments: nil, targets: ["production": VercelTarget(alias: ["api.acme.dev"])])
    ]

    static let deployments: [VercelDeployment] = [
        VercelDeployment(uid: "dpl_storefront_1", name: "storefront", url: "storefront-abc123.vercel.app",
                         state: .ready, target: "production", createdAt: 1_764_800_000_000,
                         creator: VercelCreator(uid: "u1", username: "layla", email: "layla@acme.dev"),
                         meta: VercelMeta(githubCommitRef: "main", githubCommitSha: "a1b2c3d", githubCommitMessage: "Checkout: faster cart totals", githubRepo: "acme/storefront"),
                         inspectorUrl: "https://vercel.com/acme/storefront/abc123"),
        VercelDeployment(uid: "dpl_storefront_2", name: "storefront", url: "storefront-def456.vercel.app",
                         state: .building, target: "preview", createdAt: 1_764_810_000_000,
                         creator: VercelCreator(uid: "u1", username: "layla", email: "layla@acme.dev"),
                         meta: VercelMeta(githubCommitRef: "feat/cart", githubCommitSha: "e4f5g6h", githubCommitMessage: "WIP: promo codes", githubRepo: "acme/storefront"),
                         inspectorUrl: nil),
        VercelDeployment(uid: "dpl_blog_1", name: "blog", url: "blog-xyz789.vercel.app",
                         state: .error, target: "production", createdAt: 1_764_790_000_000,
                         creator: VercelCreator(uid: "u2", username: "omar", email: "omar@acme.dev"),
                         meta: VercelMeta(githubCommitRef: "main", githubCommitSha: "i7j8k9l", githubCommitMessage: "Fix: broken MDX import", githubRepo: "acme/blog"),
                         inspectorUrl: nil),
        VercelDeployment(uid: "dpl_docs_1", name: "docs", url: "docs-qrs012.vercel.app",
                         state: .ready, target: "preview", createdAt: 1_764_780_000_000,
                         creator: VercelCreator(uid: "u2", username: "omar", email: "omar@acme.dev"),
                         meta: VercelMeta(githubCommitRef: "docs/search", githubCommitSha: "m3n4o5p", githubCommitMessage: "Add search index", githubRepo: "acme/docs"),
                         inspectorUrl: nil),
        VercelDeployment(uid: "dpl_api_1", name: "api", url: "api-tuv345.vercel.app",
                         state: .canceled, target: "production", createdAt: 1_764_770_000_000,
                         creator: VercelCreator(uid: "u1", username: "layla", email: "layla@acme.dev"),
                         meta: VercelMeta(githubCommitRef: "main", githubCommitSha: "q6r7s8t", githubCommitMessage: "Bump rate limits", githubRepo: "acme/api"),
                         inspectorUrl: nil)
    ]

    static let domains: [VercelDomain] = [
        VercelDomain(name: "storefront.acme.dev", apexName: "acme.dev", verified: true, configuredBy: "vercel"),
        VercelDomain(name: "www.storefront.acme.dev", apexName: "acme.dev", verified: true, configuredBy: "vercel"),
        VercelDomain(name: "shop.acme.dev", apexName: "acme.dev", verified: false, configuredBy: "vercel")
    ]

    static let envVars: [VercelEnvVar] = [
        VercelEnvVar(id: "env_1", key: "DATABASE_URL", value: "••••••••", type: "encrypted", target: ["production", "preview"], configurationId: nil),
        VercelEnvVar(id: "env_2", key: "NEXT_PUBLIC_SITE_URL", value: "https://storefront.acme.dev", type: "plain", target: ["production"], configurationId: nil),
        VercelEnvVar(id: "env_3", key: "STRIPE_SECRET_KEY", value: "••••••••", type: "secret", target: ["production"], configurationId: nil)
    ]

    static let cronJobs: [VercelCronJob] = [
        VercelCronJob(id: "cron_1", path: "/api/revalidate", schedule: "0 * * * *"),
        VercelCronJob(id: "cron_2", path: "/api/cleanup", schedule: "0 3 * * *")
    ]

    static let runtimeLogs: [VercelLogEvent] = [
        VercelLogEvent(id: "r1", type: "stdout", text: "GET /api/cart 200 — 42ms · iad1", created: 1_764_800_010_000, level: "info"),
        VercelLogEvent(id: "r2", type: "stdout", text: "GET /products 200 — 31ms · iad1", created: 1_764_800_011_000, level: "info"),
        VercelLogEvent(id: "r3", type: "stderr", text: "Error: Stripe key missing in preview env", created: 1_764_800_012_000, level: "error"),
        VercelLogEvent(id: "r4", type: "stdout", text: "POST /api/checkout 200 — 118ms · iad1", created: 1_764_800_013_000, level: "info"),
        VercelLogEvent(id: "r5", type: "stdout", text: "GET /api/search?q=shoes 200 — 58ms · iad1", created: 1_764_800_014_000, level: "info"),
        VercelLogEvent(id: "r6", type: "stdout", text: "warn: cold start 812ms — /api/revalidate", created: 1_764_800_015_000, level: "warning")
    ]

    static let requestLogs: [RequestLog] = [
        RequestLog(id: "q1", method: "GET", path: "/products", status: 200, durationMs: 31, date: Date(timeIntervalSinceNow: -120)),
        RequestLog(id: "q2", method: "GET", path: "/checkout", status: 200, durationMs: 96, date: Date(timeIntervalSinceNow: -240)),
        RequestLog(id: "q3", method: "POST", path: "/api/checkout", status: 200, durationMs: 118, date: Date(timeIntervalSinceNow: -300)),
        RequestLog(id: "q4", method: "GET", path: "/api/search?q=shoes", status: 200, durationMs: 58, date: Date(timeIntervalSinceNow: -420)),
        RequestLog(id: "q5", method: "GET", path: "/old-pricing", status: 404, durationMs: 12, date: Date(timeIntervalSinceNow: -600)),
        RequestLog(id: "q6", method: "POST", path: "/api/webhook", status: 500, durationMs: 204, date: Date(timeIntervalSinceNow: -900))
    ]

    static let logLines: [VercelLogEvent] = [
        VercelLogEvent(id: "1", type: "stdout", text: "Running build in Washington, D.C., USA (East) – iad1", created: 1_764_800_000_000, level: "info"),
        VercelLogEvent(id: "2", type: "stdout", text: "Cloning github.com/acme/storefront (Branch: main, Commit: a1b2c3d)", created: 1_764_800_001_000, level: "info"),
        VercelLogEvent(id: "3", type: "stdout", text: "Installing dependencies… 412 packages", created: 1_764_800_002_000, level: "info"),
        VercelLogEvent(id: "4", type: "stdout", text: "▲ Next.js 15.2.1 — Compiled successfully in 41.2s", created: 1_764_800_003_000, level: "info"),
        VercelLogEvent(id: "5", type: "stderr", text: "warn: unused import in components/Cart.tsx", created: 1_764_800_004_000, level: "warning"),
        VercelLogEvent(id: "6", type: "stdout", text: "Build completed. Uploading build outputs…", created: 1_764_800_005_000, level: "info"),
        VercelLogEvent(id: "7", type: "stdout", text: "Deployment ready: https://storefront.acme.dev", created: 1_764_800_006_000, level: "info")
    ]

    static let usage = VercelUsage(
        plan: "Pro", periodStart: Date(timeIntervalSinceNow: -2_592_000), periodEnd: Date(timeIntervalSinceNow: 2_592_000),
        includedCreditCents: 2_000_000, usedCreditCents: 1_243_500,
        spendByProduct: [
            ProductSpend(product: "Functions", cents: 642_000),
            ProductSpend(product: "Bandwidth", cents: 318_500),
            ProductSpend(product: "Builds", cents: 183_000),
            ProductSpend(product: "Storage", cents: 100_000)
        ])

    static let analytics = AnalyticsSummary(
        visitors: 48_203, pageviews: 121_940,
        topPages: [AnalyticsRow(label: "/", value: 38_204), AnalyticsRow(label: "/products", value: 21_118), AnalyticsRow(label: "/pricing", value: 12_940), AnalyticsRow(label: "/blog", value: 9_311)],
        topReferrers: [AnalyticsRow(label: "google.com", value: 18_402), AnalyticsRow(label: "x.com", value: 6_118), AnalyticsRow(label: "github.com", value: 3_204)],
        devices: [AnalyticsRow(label: "iPhone", value: 21_940), AnalyticsRow(label: "Desktop", value: 18_203), AnalyticsRow(label: "Android", value: 8_060)])

    static let alerts: [AlertItem] = [
        AlertItem(id: "al_1", title: "Deploy failed", body: "blog · main · Fix: broken MDX import", date: Date(timeIntervalSinceNow: -3_600), kind: .failed),
        AlertItem(id: "al_2", title: "Deploy shipped", body: "storefront · main · Checkout: faster cart totals", date: Date(timeIntervalSinceNow: -7_200), kind: .shipped),
        AlertItem(id: "al_3", title: "Deploy promoted", body: "docs · preview → production", date: Date(timeIntervalSinceNow: -86_400), kind: .promoted)
    ]
}
