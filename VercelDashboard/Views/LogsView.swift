import SwiftUI
import UIKit

struct LogsView: View {
    let deployment: VercelDeployment
    @EnvironmentObject var state: AppState
    @StateObject private var vm = LogsViewModel()
    @State private var showShare = false

    var body: some View {
        ZStack {
            Glass.background.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 14) {
                Text("Build Logs").font(.serifTitle(28)).foregroundStyle(.white)
                MonoStatusLabel(text: "\(deployment.name ?? "") · \(deployment.branch ?? "main")", dot: deployment.displayState.color)
                HStack {
                    Picker("Level", selection: $vm.levelFilter) {
                        Text("All").tag("All"); Text("info").tag("info"); Text("warning").tag("warning"); Text("error").tag("error")
                    }.pickerStyle(.segmented)
                    Toggle("Live", isOn: $vm.isLive).toggleStyle(.switch)
                }
                HStack {
                    Image(systemName: "magnifyingglass").foregroundStyle(Glass.faint)
                    TextField("Filter logs", text: $vm.searchText).font(.system(size: 14))
                }
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 12).fill(.white.opacity(0.07)))
                ScrollView {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(Array(vm.filtered.enumerated()), id: \.offset) { _, event in
                            HStack(alignment: .top, spacing: 8) {
                                Text(event.displayLevel.uppercased()).font(.monoLabel(10))
                                    .foregroundStyle(levelColor(event.displayLevel))
                                    .frame(width: 62, alignment: .leading)
                                Text(event.message).font(.monoBody()).foregroundStyle(.white.opacity(0.9))
                            }
                        }
                        if vm.filtered.isEmpty {
                            Text("No log lines match.").foregroundStyle(Glass.muted).padding()
                        }
                    }
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color.black.opacity(0.7)))
                }
                HStack(spacing: 12) {
                    GlassPillButton(title: "Copy logs") {
                        UIPasteboard.general.string = vm.filtered.map(\.message).joined(separator: "\n")
                    }
                    GlassPillButton(title: "Hand off to AI") { showShare = true }
                }
                .sheet(isPresented: $showShare) {
                    ShareSheet(text: "Failing build for \(deployment.name ?? "") (\(deployment.branch ?? "")):\n" + vm.filtered.map(\.message).joined(separator: "\n"))
                }
            }
            .padding(20)
        }
        .task { await vm.load(deployment: deployment, state: state) }
    }

    private func levelColor(_ level: String) -> Color {
        switch level {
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
