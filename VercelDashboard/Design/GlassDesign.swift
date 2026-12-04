import SwiftUI

// MARK: - Concept A · Obsidian Glass
// From-scratch design system for the Vercel Dashboard rebuild (v4).
// Canvas: obsidian black #0A0A0B with a slate-blue radial glow at the top.
// Cards: frosted glass — white 8–12% fill, white 12% border, 14–20pt radius.
// Type: SF Pro Display for titles (28–34pt), SF Pro Text for body,
// SF Mono only for commit hashes and URLs.
// Colour rules: green only for "Ready", red reserved for failures,
// Vercel blue #0070F3 only for links, pink #FA2E52 for primary actions.
// Original design — no the reference app / the reference screenshot branding, code, or assets.

enum Glass {
    static let background = Color(red: 0.04, green: 0.04, blue: 0.04) // #0A0A0B
    static let surface = Color(red: 0.11, green: 0.11, blue: 0.13) // #1C1C22
    static let glow = Color(red: 0.12, green: 0.16, blue: 0.23) // #1E293B
    static let line = Color(red: 0.15, green: 0.15, blue: 0.17) // #26262B
    static let card = Color.white.opacity(0.08)
    static let cardBorder = Color.white.opacity(0.12)
    static let pink = Color(red: 0.98, green: 0.18, blue: 0.32) // #FA2E52
    static let pinkSoft = Color(red: 0.98, green: 0.18, blue: 0.32).opacity(0.18)
    static let blue = Color(red: 0.0, green: 0.44, blue: 0.95) // #0070F3 — links only
    static let green = Color(red: 0.0, green: 0.78, blue: 0.33) // #00C853 — Ready only
    static let readyDot = Color(red: 0.13, green: 0.77, blue: 0.37) // #22C55E
    static let readyPillBackground = Color(red: 0.02, green: 0.18, blue: 0.09) // #052E16
    static let readyText = Color(red: 0.29, green: 0.87, blue: 0.50) // #4ADE80
    static let amber = Color(red: 1.0, green: 0.75, blue: 0.25)
    static let red = Color(red: 1.0, green: 0.27, blue: 0.27) // #FF4444 — failures only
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
    /// SF Mono for commit hashes and URLs only.
    static func monoHash(_ size: CGFloat = 12) -> Font {
        .system(size: size, weight: .regular, design: .monospaced)
    }
}

/// Number formatting shared by analytics / usage screens.
func formatCount(_ value: Int) -> String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
}

func timeAgo(_ date: Date?) -> String {
    guard let date else { return "—" }
    let formatter = RelativeDateTimeFormatter()
    formatter.unitsStyle = .abbreviated
    return formatter.localizedString(for: date, relativeTo: Date())
}

// MARK: - Background

/// Obsidian canvas: deep black, slate-blue radial glow at the top,
/// and a barely-visible grid so the surface reads as glass, not flat black.
struct ObsidianBackground: View {
    var body: some View {
        ZStack {
            Glass.background.ignoresSafeArea()
            RadialGradient(
                colors: [Glass.glow.opacity(0.55), Color.clear],
                center: .top,
                startRadius: 40,
                endRadius: 520
            )
            .ignoresSafeArea()
            GridBackground()
                .opacity(0.45)
        }
    }
}

struct GridBackground: View {
    var body: some View {
        GeometryReader { _ in
            Canvas { context, size in
                let step: CGFloat = 44
                let path = Path { p in
                    var x: CGFloat = 0
                    while x <= size.width { p.move(to: CGPoint(x: x, y: 0)); p.addLine(to: CGPoint(x: x, y: size.height)); x += step }
                    var y: CGFloat = 0
                    while y <= size.height { p.move(to: CGPoint(x: 0, y: y)); p.addLine(to: CGPoint(x: size.width, y: y)); y += step }
                }
                context.stroke(path, with: .color(.white.opacity(0.03)), lineWidth: 0.5)
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Labels & pills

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

/// The Concept A status pill: Ready is a dark-green pill with bright text
/// and a vivid dot; building is amber; failures are red; the rest are grey.
struct StatusPill: View {
    let state: DeploymentState
    var body: some View {
        HStack(spacing: 6) {
            Circle().fill(pillDot).frame(width: 7, height: 7)
            Text(state.label.uppercased())
                .font(.monoLabel(10))
                .tracking(1)
        }
        .foregroundStyle(pillText)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Capsule().fill(pillBackground))
    }

    private var pillDot: Color {
        switch state {
        case .ready: return Glass.readyDot
        case .building, .queued, .initializing: return Glass.amber
        case .error: return Glass.red
        case .canceled, .unknown: return Color.gray
        }
    }
    private var pillText: Color {
        switch state {
        case .ready: return Glass.readyText
        case .building, .queued, .initializing: return Glass.amber
        case .error: return Glass.red
        case .canceled, .unknown: return Color.gray
        }
    }
    private var pillBackground: Color {
        switch state {
        case .ready: return Glass.readyPillBackground
        case .building, .queued, .initializing: return Glass.amber.opacity(0.14)
        case .error: return Glass.red.opacity(0.14)
        case .canceled, .unknown: return Color.white.opacity(0.08)
        }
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

// MARK: - Cards & buttons

struct GlassCard<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(Glass.cardBorder, lineWidth: 1)
                    )
            )
            .shadow(color: .black.opacity(0.4), radius: 20, y: 8)
    }
}

/// A single glass row: icon dot, title, subtitle, trailing chevron.
struct GlassRow: View {
    let title: String
    var subtitle: String? = nil
    var systemImage: String = "chevron.right"
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                if let subtitle {
                    Text(subtitle).font(.monoBody(12)).foregroundStyle(Glass.muted).lineLimit(1)
                }
            }
            Spacer()
            Image(systemName: systemImage).foregroundStyle(Glass.faint)
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Glass.card))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Glass.cardBorder, lineWidth: 1))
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

// MARK: - Charts

/// Minimal white sparkline used on Overview / Project hero metrics.
struct Sparkline: View {
    let points: [Double]
    var color: Color = .white
    var body: some View {
        GeometryReader { geo in
            Path { path in
                guard points.count > 1 else { return }
                let maxValue = points.max() ?? 1
                let minValue = points.min() ?? 0
                let span = max(maxValue - minValue, 1)
                let width = geo.size.width
                let height = geo.size.height
                for (index, value) in points.enumerated() {
                    let x = width * CGFloat(index) / CGFloat(points.count - 1)
                    let y = height - CGFloat((value - minValue) / span) * (height - 6) - 3
                    if index == 0 { path.move(to: CGPoint(x: x, y: y)) }
                    else { path.addLine(to: CGPoint(x: x, y: y)) }
                }
            }
            .stroke(color, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
        }
    }
}

/// Deterministic pseudo-series for a hero metric, so the sparkline is
/// stable between renders. Derived from a seed string (e.g. project name).
func sparklinePoints(seed: String, count: Int = 14, base: Double = 100) -> [Double] {
    var seedValue = 0
    for scalar in seed.unicodeScalars { seedValue = (seedValue &* 31) &+ Int(scalar.value) }
    var points: [Double] = []
    var current = base
    for index in 0..<count {
        seedValue = (seedValue &* 1103515245 &+ 12345) % 2_147_483_647
        let drift = Double(seedValue % 40) - 18
        current = max(20, current + drift + Double(index) * 2)
        points.append(current)
    }
    return points
}

// MARK: - Inputs

struct SearchField: View {
    @Binding var text: String
    let placeholder: String
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass").foregroundStyle(Glass.faint)
            TextField(placeholder, text: $text)
                .font(.system(size: 15))
                .foregroundStyle(.white)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 16).fill(.white.opacity(0.07)))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Glass.cardBorder, lineWidth: 1))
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
