import SwiftUI
import UIKit

// Concept B · Midnight — Logs.
// NEW in v7: three log kinds, not just build logs — Build, Runtime and
// Requests (the user asked for the missing Vercat pages). Build logs
// come from the deployment events endpoint. Runtime logs use the same
// events feed and say so — full runtime logs need a Vercel Log Drain /
// the Logs dashboard, which the public REST API does not return.
// Request logs are Demo sample rows in Demo Mode; in live mode the
// screen links out to the Vercel Logs dashboard instead of inventing
// rows. Level chips, search, Live toggle, copy, and "Hand off to AI"
// with separate ChatGPT / Claude prompts via the share sheet.

/// Top-level Logs tab: pick a deployment, then open its logs.
struct LogsHomeView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        List {
            Section("Pick a deployment · \(state.deployments.count) total") {
                ForEach(state.deployments.sorted { ($0.createdAt ?? 0) > ($1.createdAt ?? 0) }) { deployment in
                    DeploymentRow(deployment: deployment)
                }
                if state.deployments.isEmpty {
                    Text("No deployments yet.")
                        .font(.appBody(17)).foregroundStyle(Midnight.secondary)
                        .frame(minHeight: 56, alignment: .leading)
                        .listRowBackground(Midnight.card)
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Midnight.background)
        .refreshable { await state.refreshAll() }
        .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 104) }
    }
}

enum LogKind: String, CaseIterable {
    case build = "Build"
    case runtime = "Runtime"
    case requests = "Requests"
}

struct LogsView: View {
    let deployment: VercelDeployment
    @EnvironmentObject var state: AppState
    @StateObject private var vm = LogsViewModel()
    @State private var kind: LogKind = .build
    @State private var showShare = false
    @State private var shareText = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            MidnightCard {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        StatusPill(state: deployment.displayState)
                        Spacer()
                        Toggle("Live", isOn: $vm.isLive).toggleStyle(.switch).tint(Midnight.accent)
                    }
                    Text("Logs").font(.displayTitle(28)).foregroundStyle(Midnight.text)
                    StatusLabel(text: "\(deployment.name ?? "") · \(deployment.branch ?? "main")", dot: deployment.displayState.color)
                }
            }
            Picker("Log kind", selection: $kind) {
                ForEach(LogKind.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            if kind != .requests {
                HStack(spacing: 8) {
                    ForEach(["All", "info", "warning", "error"], id: \.self) { level in
                        levelChip(level)
                    }
                }
            }
            SearchField(text: $vm.searchText, placeholder: kind == .requests ? "Filter requests" : "Filter logs")
            switch kind {
            case .build:
                logTerminal(lines: vm.filtered.map { ($0.message, levelColor($0.displayLevel)) },
                            emptyText: "No log lines match.")
            case .runtime:
                VStack(alignment: .leading, spacing: 10) {
                    logTerminal(lines: vm.filteredRuntime.map { ($0.message, levelColor($0.displayLevel)) },
                                emptyText: "No runtime lines match.")
                    Text("Runtime feed shows this deployment's events. Full runtime logs need a Vercel Log Drain or the Logs dashboard — the public REST API does not return them.")
                        .font(.appBody(14)).foregroundStyle(Midnight.secondary)
                }
            case .requests:
                requestsList
            }
            HStack(spacing: 12) {
                SecondaryButton(title: "Copy") {
                    UIPasteboard.general.string = currentText
                }
                SecondaryButton(title: "Ask ChatGPT") { shareWithAI(agent: "ChatGPT") }
                SecondaryButton(title: "Ask Claude") { shareWithAI(agent: "Claude") }
            }
            Spacer()
            Text("\(lineCount) lines").font(.monoBody(11)).foregroundStyle(Midnight.tertiary)
        }
        .padding(20)
        .background(Midnight.background)
        .navigationTitle("Logs")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showShare) { ShareSheet(text: shareText) }
        .task { await vm.load(deployment: deployment, state: state) }
    }

    private var requestsList: some View {
        Group {
            if state.isDemoMode {
                List {
                    ForEach(vm.filteredRequests) { request in
                        HStack(spacing: 12) {
                            Text(request.method)
                                .font(.monoLabel(11)).foregroundStyle(.white)
                                .padding(.horizontal, 8).padding(.vertical, 4)
                                .background(Capsule().fill(statusColor(request.status)))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(request.path).font(.monoBody()).foregroundStyle(Midnight.text).lineLimit(1)
                                Text("\(request.status) · \(request.durationMs)ms · \(timeAgo(request.date))")
                                    .font(.monoBody(11)).foregroundStyle(Midnight.secondary)
                            }
                            Spacer()
                        }
                        .frame(minHeight: 56)
                        .listRowBackground(Midnight.card)
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
                .frame(minHeight: 220)
            } else {
                MidnightCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Request logs live in Vercel").font(.appTitle(17)).foregroundStyle(Midnight.text)
                        Text("The public REST API does not return request logs. Open the Logs dashboard for this deployment instead.")
                            .font(.appBody(15)).foregroundStyle(Midnight.secondary)
                        if let url = URL(string: "https://vercel.com/dashboard") {
                            Link("Open Vercel Logs", destination: url)
                                .font(.appBody(17)).foregroundStyle(Midnight.accent)
                                .frame(minHeight: 44)
                        }
                    }
                }
            }
            if state.isDemoMode {
                Text("Demo — sample request rows, not live traffic.")
                    .font(.appLabel(12)).foregroundStyle(Midnight.orange)
            }
        }
    }

    private func logTerminal(lines: [(String, Color)], emptyText: String) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                    Text(line.0).font(.monoBody()).foregroundStyle(line.1)
                }
                if lines.isEmpty {
                    Text(emptyText).font(.appBody(15)).foregroundStyle(Midnight.secondary)
                        .padding(.vertical, 8)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(Midnight.terminal, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Midnight.separator.opacity(0.5), lineWidth: 1).allowsHitTesting(false))
        }
    }

    private var currentText: String {
        switch kind {
        case .build: return vm.filtered.map(\.message).joined(separator: "\n")
        case .runtime: return vm.filteredRuntime.map(\.message).joined(separator: "\n")
        case .requests: return vm.filteredRequests.map { "\($0.method) \($0.path) \($0.status) \($0.durationMs)ms" }.joined(separator: "\n")
        }
    }

    private var lineCount: Int {
        switch kind {
        case .build: return vm.filtered.count
        case .runtime: return vm.filteredRuntime.count
        case .requests: return vm.filteredRequests.count
        }
    }

    private func shareWithAI(agent: String) {
        shareText = """
        Hi \(agent) — I have a failing Vercel deployment: \(deployment.name ?? "") (\(deployment.branch ?? "main"), \(deployment.displayState.label)).
        Here are the \(kind.rawValue.lowercased()) logs. Please explain the most likely cause and the fix:

        \(currentText)
        """
        showShare = true
    }

    private func levelChip(_ level: String) -> some View {
        let selected = vm.levelFilter == level
        return Button {
            vm.levelFilter = level
        } label: {
            Text(level)
                .font(.monoLabel(11))
                .foregroundStyle(selected ? .white : Midnight.secondary)
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(Capsule().fill(selected ? Midnight.accent : Midnight.card))
        }
        .buttonStyle(.plain)
    }

    private func levelColor(_ level: String) -> Color {
        switch level.lowercased() {
        case "warning": return Midnight.orange
        case "error": return Midnight.red
        default: return Midnight.green
        }
    }

    private func statusColor(_ status: Int) -> Color {
        switch status {
        case 200..<300: return Midnight.green
        case 300..<400: return Midnight.teal
        case 400..<500: return Midnight.orange
        default: return Midnight.red
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let text: String
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [text], applicationActivities: nil)
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}
