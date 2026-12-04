import SwiftUI
import UIKit

// Concept A · Logs — dashboard-style log feed.
// Top-level Logs tab picks a deployment, then shows the terminal:
// level chips, search, a Live toggle, copy, and "Hand off to AI"
// which shares the failing build to ChatGPT / Claude via the share sheet.

/// Top-level Logs tab: pick a deployment, then open its terminal.
struct LogsHomeView: View {
    @EnvironmentObject var state: AppState
    @State private var selectedDeployment: VercelDeployment?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Pick a deployment", trailing: "\(state.deployments.count) total")
                ForEach(state.deployments.sorted { ($0.createdAt ?? 0) > ($1.createdAt ?? 0) }) { deployment in
                    DeploymentRow(deployment: deployment) { selectedDeployment = deployment }
                }
                if state.deployments.isEmpty {
                    GlassCard {
                        Text("No deployments yet.").font(.system(size: 15)).foregroundStyle(Glass.muted)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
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
            ObsidianBackground()
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        StatusPill(state: deployment.displayState)
                        Spacer()
                        Toggle("Live", isOn: $vm.isLive).toggleStyle(.switch).tint(Glass.pink)
                    }
                    Text("Build Logs").font(.serifTitle(28)).foregroundStyle(.white)
                    MonoStatusLabel(text: "\(deployment.name ?? "") · \(deployment.branch ?? "main")", dot: deployment.displayState.color)
                }
                HStack(spacing: 8) {
                    ForEach(["All", "info", "warning", "error"], id: \.self) { level in
                        levelChip(level)
                    }
                }
                SearchField(text: $vm.searchText, placeholder: "Filter logs")
                ScrollView {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(Array(vm.filtered.enumerated()), id: \.offset) { _, event in
                            HStack(alignment: .top, spacing: 10) {
                                Text(event.displayLevel.uppercased())
                                    .font(.monoLabel(10))
                                    .foregroundStyle(levelColor(event.displayLevel))
                                    .frame(width: 62, alignment: .leading)
                                Text(event.message)
                                    .font(.monoBody())
                                    .foregroundStyle(.white.opacity(0.9))
                                Spacer()
                            }
                        }
                        if vm.filtered.isEmpty {
                            Text("No log lines match.")
                                .font(.system(size: 14))
                                .foregroundStyle(Glass.muted)
                                .padding(.vertical, 8)
                        }
                    }
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color.black.opacity(0.7)))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Glass.cardBorder, lineWidth: 1))
                }
                HStack(spacing: 12) {
                    GlassPillButton(title: "Copy logs") {
                        UIPasteboard.general.string = vm.filtered.map(\.message).joined(separator: "\n")
                    }
                    GlassPillButton(title: "Hand off to AI") { showShare = true }
                    Spacer()
                    Text("\(vm.filtered.count) lines").font(.monoBody(11)).foregroundStyle(Glass.faint)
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
            Text(level.uppercased())
                .font(.monoLabel(11))
                .tracking(1)
                .foregroundStyle(selected ? .white : Glass.muted)
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(Capsule().fill(selected ? Glass.pink : Color.white.opacity(0.08)))
        }
        .buttonStyle(.plain)
    }

    private func levelColor(_ level: String) -> Color {
        switch level.lowercased() {
        case "warning": return Glass.amber
        case "error": return Glass.red
        default: return Glass.green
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
