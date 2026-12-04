import SwiftUI
import UIKit

// Concept C · Bento Ops — Logs.
// Board: "Tile header + terminal tile below. Logs framed as one big tile."
// Top-level Logs tab picks a deployment (wide status-edge tiles), then
// shows the log terminal: level chips, search, Live toggle, copy, and
// "Hand off to AI" which shares the failing build via the share sheet.

/// Top-level Logs tab: pick a deployment, then open its terminal.
struct LogsHomeView: View {
    @EnvironmentObject var state: AppState
    @State private var selectedDeployment: VercelDeployment?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Pick a deployment", trailing: "\(state.deployments.count) total")
                ForEach(state.deployments.sorted { ($0.createdAt ?? 0) > ($1.createdAt ?? 0) }) { deployment in
                    DeploymentTile(deployment: deployment) { selectedDeployment = deployment }
                }
                if state.deployments.isEmpty {
                    BentoTile {
                        Text("No deployments yet.").font(.bentoBody(15)).foregroundStyle(Bento.muted)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 20)
        }
        .refreshable { await state.refreshAll() }
        .sheet(item: $selectedDeployment) { deployment in LogsView(deployment: deployment) }
    }
}

struct LogsView: View {
    let deployment: VercelDeployment
    @EnvironmentObject var state: AppState
    @StateObject private var vm = LogsViewModel()
    @State private var showShare = false

    var body: some View {
        ZStack {
            BentoBackground()
            VStack(alignment: .leading, spacing: 14) {
                // Tile header.
                BentoTile {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            StatusPill(state: deployment.displayState)
                            Spacer()
                            Toggle("Live", isOn: $vm.isLive).toggleStyle(.switch).tint(Bento.amber)
                        }
                        Text("Build logs").font(.bentoTitle(28)).foregroundStyle(Bento.text)
                        StatusLabel(text: "\(deployment.name ?? "") · \(deployment.branch ?? "main")", dot: deployment.displayState.color)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                HStack(spacing: 8) {
                    ForEach(["All", "info", "warning", "error"], id: \.self) { level in
                        levelChip(level)
                    }
                }
                SearchField(text: $vm.searchText, placeholder: "Filter logs")
                // Terminal tile — the whole log feed is one big tile.
                ScrollView {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(Array(vm.filtered.enumerated()), id: \.offset) { _, event in
                            HStack(alignment: .top, spacing: 10) {
                                Text(event.displayLevel)
                                    .font(.monoLabel(10))
                                    .foregroundStyle(levelColor(event.displayLevel))
                                    .frame(width: 62, alignment: .leading)
                                Text(event.message)
                                    .font(.monoBody())
                                    .foregroundStyle(Bento.text.opacity(0.9))
                                Spacer()
                            }
                        }
                        if vm.filtered.isEmpty {
                            Text("No log lines match.")
                                .font(.bentoBody(14))
                                .foregroundStyle(Bento.muted)
                                .padding(.vertical, 8)
                        }
                    }
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 20).fill(Bento.tileDark))
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(Bento.border, lineWidth: 1))
                }
                HStack(spacing: 12) {
                    BentoPillButton(title: "Copy logs") {
                        UIPasteboard.general.string = vm.filtered.map(\.message).joined(separator: "\n")
                    }
                    BentoPillButton(title: "Hand off to AI") { showShare = true }
                    Spacer()
                    Text("\(vm.filtered.count) lines").font(.monoBody(11)).foregroundStyle(Bento.faint)
                }
                .sheet(isPresented: $showShare) {
                    ShareSheet(text: "Failing build for \(deployment.name ?? "") (\(deployment.branch ?? "")):\n" + vm.filtered.map(\.message).joined(separator: "\n"))
                }
            }
            .padding(20)
        }
        .task { await vm.load(deployment: deployment, state: state) }
    }

    private func levelChip(_ level: String) -> some View {
        let selected = vm.levelFilter == level
        return Button {
            vm.levelFilter = level
        } label: {
            Text(level)
                .font(.monoLabel(11))
                .foregroundStyle(selected ? Bento.background : Bento.muted)
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(Capsule().fill(selected ? Bento.amber : Bento.surface2))
                .overlay(Capsule().stroke(selected ? Color.clear : Bento.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func levelColor(_ level: String) -> Color {
        switch level.lowercased() {
        case "warning": return Bento.amber
        case "error": return Bento.red
        default: return Bento.success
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
