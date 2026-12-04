import SwiftUI

// MARK: - Design language
// Dark glass, inspired by the reference screenshot: near-black background
// with a faint grid, large serif display title, small monospace uppercase
// labels, glass cards, a black terminal card, and a bright pink pill button.
// This is an original design for a Vercel dashboard — no Vamp branding.

enum Glass {
    static let background = Color(red: 0.02, green: 0.02, blue: 0.03)
    static let card = Color.white.opacity(0.06)
    static let cardBorder = Color.white.opacity(0.14)
    static let pink = Color(red: 0.98, green: 0.18, blue: 0.32) // #FA2E52
    static let pinkSoft = Color(red: 0.98, green: 0.18, blue: 0.32).opacity(0.18)
    static let green = Color(red: 0.20, green: 0.85, blue: 0.45)
    static let amber = Color(red: 1.0, green: 0.75, blue: 0.25)
    static let red = Color(red: 1.0, green: 0.35, blue: 0.35)
    static let muted = Color.white.opacity(0.55)
    static let faint = Color.white.opacity(0.32)
}

extension Font {
    static func serifTitle(_ size: CGFloat = 34) -> Font {
        .system(size: size, weight: .semibold, design: .serif)
    }
    static func monoLabel(_ size: CGFloat = 12) -> Font {
        .system(size: size, weight: .semibold, design: .monospaced)
    }
    static func monoBody(_ size: CGFloat = 13) -> Font {
        .system(size: size, weight: .regular, design: .monospaced)
    }
}

struct GridBackground: View {
    var body: some View {
        GeometryReader { geo in
            Canvas { context, size in
                let step: CGFloat = 44
                let path = Path { p in
                    var x: CGFloat = 0
                    while x <= size.width { p.move(to: CGPoint(x: x, y: 0)); p.addLine(to: CGPoint(x: x, y: size.height)); x += step }
                    var y: CGFloat = 0
                    while y <= size.height { p.move(to: CGPoint(x: 0, y: y)); p.addLine(to: CGPoint(x: size.width, y: y)); y += step }
                }
                context.stroke(path, with: .color(.white.opacity(0.045)), lineWidth: 0.5)
            }
        }
        .ignoresSafeArea()
    }
}

struct MonoStatusLabel: View {
    let text: String
    var dot: Color? = Glass.green
    var body: some View {
        HStack(spacing: 8) {
            if let dot { Circle().fill(dot).frame(width: 8, height: 8) }
            Text(text.uppercased())
                .font(.monoLabel())
                .tracking(2)
                .foregroundStyle(Glass.muted)
        }
    }
}

struct GlassCard<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .stroke(Glass.cardBorder, lineWidth: 1)
                    )
            )
            .shadow(color: .black.opacity(0.4), radius: 20, y: 8)
    }
}

struct PinkPillButton: View {
    let title: String
    var systemImage: String = "arrow.right"
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Text(title).font(.system(size: 17, weight: .bold))
                Image(systemName: systemImage).font(.system(size: 15, weight: .bold))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
            .background(Capsule().fill(Glass.pink))
            .shadow(color: Glass.pink.opacity(0.45), radius: 18, y: 6)
        }
        .buttonStyle(.plain)
    }
}

struct GlassPillButton: View {
    let title: String
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 11)
                .background(Capsule().fill(.white.opacity(0.12)))
                .overlay(Capsule().stroke(Glass.cardBorder, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

struct TerminalCard: View {
    let lines: [(String, Color)]
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                Text(line.0).font(.monoBody()).foregroundStyle(line.1)
            }
            HStack { Text("$").font(.monoBody()).foregroundStyle(Glass.green); Rectangle().fill(.white).frame(width: 10, height: 18) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.black.opacity(0.85)))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.white.opacity(0.08), lineWidth: 1))
    }
}

struct StatusDot: View {
    let state: DeploymentState
    var body: some View {
        Circle().fill(state.color).frame(width: 9, height: 9)
            .shadow(color: state.color.opacity(0.7), radius: 6)
    }
}

struct SectionHeader: View {
    let title: String
    var trailing: String? = nil
    var body: some View {
        HStack {
            Text(title.uppercased()).font(.monoLabel()).tracking(2).foregroundStyle(Glass.muted)
            Spacer()
            if let trailing { Text(trailing).font(.system(size: 14, weight: .semibold)).foregroundStyle(Glass.faint) }
        }
        .padding(.horizontal, 4)
    }
}

extension View {
    func glassTabBarStyle() -> some View {
        self.background(.ultraThinMaterial)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(Glass.cardBorder, lineWidth: 1))
            .shadow(color: .black.opacity(0.5), radius: 24, y: 10)
    }
}
