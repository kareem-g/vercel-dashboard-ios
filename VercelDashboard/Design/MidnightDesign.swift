import SwiftUI

// MARK: - Concept B · Midnight (approved), v7
// Apple's Human Interface Guidelines + iOS 26 Liquid Glass, applied
// exactly as the board specifies — "The stock iOS app, after dark":
//   Background #000000 (true black) · Cards/lists #1C1C1E
//   Accent System Blue #0A84FF (dark) · Green #30D158
//   Orange #FF9F0A · Red #FF453A · Teal #64D2FF
// Type: SF Pro · Large Title 34 → Body 17 (17pt body floor, Dynamic Type).
// Navigation: TabView + NavigationStack. Rows ≥ 56pt, tabs ≥ 44pt.
//
// THE GLASS RULE (HIG, and the lesson from v6): Liquid Glass belongs to
// the FUNCTIONAL layer only — the floating tab bar and its split-off
// search island. Every card, list row and chart is a flat, solid fill —
// standard material, fully tappable, no sheen overlay, never glass on
// glass. v6 put glass on every tile; that is what the HIG forbids, and
// its sheen overlays are what ate taps. Here the tab bar pill is the
// only glass surface in the app (ultraThinMaterial in a capsule — on
// iOS 26 the system material adopts Liquid Glass automatically; the
// project builds with the Xcode 16 / iOS 17 SDK, which has no
// .glassEffect symbol, so material is the correct way to express it).
// Original design — no code, assets, or branding from any other app.

enum Midnight {
    static let background = Color.black // #000000
    static let card = Color(red: 0.11, green: 0.11, blue: 0.12) // #1C1C1E
    static let card2 = Color(red: 0.173, green: 0.173, blue: 0.18) // #2C2C2E
    static let separator = Color(red: 0.33, green: 0.33, blue: 0.345)
    static let text = Color.white
    static let secondary = Color(red: 0.92, green: 0.92, blue: 0.96).opacity(0.6)
    static let tertiary = Color(red: 0.92, green: 0.92, blue: 0.96).opacity(0.3)
    static let accent = Color(red: 0.039, green: 0.518, blue: 1.0) // #0A84FF
    static let accentSoft = Color(red: 0.039, green: 0.518, blue: 1.0).opacity(0.15)
    static let green = Color(red: 0.188, green: 0.82, blue: 0.345) // #30D158
    static let greenSoft = Color(red: 0.188, green: 0.82, blue: 0.345).opacity(0.15)
    static let orange = Color(red: 1.0, green: 0.624, blue: 0.039) // #FF9F0A
    static let orangeSoft = Color(red: 1.0, green: 0.624, blue: 0.039).opacity(0.15)
    static let red = Color(red: 1.0, green: 0.271, blue: 0.227) // #FF453A
    static let redSoft = Color(red: 1.0, green: 0.271, blue: 0.227).opacity(0.15)
    static let teal = Color(red: 0.392, green: 0.824, blue: 1.0) // #64D2FF
    static let pink = Color(red: 1.0, green: 0.216, blue: 0.373) // #FF375F
    static let success = green
    static let successSoft = greenSoft
    static let warning = orange
    static let warningSoft = orangeSoft
    static let link = accent
    static let terminal = Color.black
}

extension Font {
    /// SF Pro, bold — Large Title is 34pt (used for hero numbers).
    static func displayTitle(_ size: CGFloat = 34) -> Font {
        .system(size: size, weight: .bold)
    }
    static func appTitle(_ size: CGFloat = 20) -> Font {
        .system(size: size, weight: .bold)
    }
    static func appBody(_ size: CGFloat = 17) -> Font {
        .system(size: size, weight: .regular)
    }
    static func appLabel(_ size: CGFloat = 13) -> Font {
        .system(size: size, weight: .semibold)
    }
    static func appNumber(_ size: CGFloat = 28) -> Font {
        .system(size: size, weight: .bold)
    }
    /// Monospace only for commit hashes, URLs, schedules and log lines.
    static func monoLabel(_ size: CGFloat = 12) -> Font {
        .system(size: size, weight: .semibold, design: .monospaced)
    }
    static func monoBody(_ size: CGFloat = 13) -> Font {
        .system(size: size, weight: .regular, design: .monospaced)
    }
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

// MARK: - Content layer: flat solid cards (NEVER glass)

/// The base content card — a flat solid #1C1C1E fill, 20pt radius.
/// No material, no sheen, no blur: content is content, and it is
/// fully tappable. (HIG: glass is for the navigation layer only.)
struct MidnightCard<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    var body: some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Midnight.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

/// Small uppercase caption used above hero numbers and sections.
struct CaptionLabel: View {
    let text: String
    var color: Color = Midnight.secondary
    var body: some View {
        Text(text.uppercased())
            .font(.appLabel(13))
            .foregroundStyle(color)
    }
}

/// Section header for grouped content.
struct SectionHeader: View {
    let title: String
    var trailing: String? = nil
    var body: some View {
        HStack {
            Text(title).font(.appLabel(13)).foregroundStyle(Midnight.secondary)
            Spacer()
            if let trailing { Text(trailing).font(.appBody(13)).foregroundStyle(Midnight.tertiary) }
        }
        .padding(.horizontal, 4)
    }
}

// MARK: - Status

struct StatusLabel: View {
    let text: String
    var dot: Color? = Midnight.green
    var body: some View {
        HStack(spacing: 8) {
            if let dot { Circle().fill(dot).frame(width: 8, height: 8) }
            Text(text)
                .font(.appLabel(13))
                .foregroundStyle(Midnight.secondary)
        }
    }
}

/// Status pill: flat tinted background, no glass, no sheen.
struct StatusPill: View {
    let state: DeploymentState
    var body: some View {
        HStack(spacing: 6) {
            Circle().fill(pillDot).frame(width: 7, height: 7)
            Text(state.label)
                .font(.monoLabel(10))
        }
        .foregroundStyle(pillText)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Capsule().fill(pillBackground))
    }

    private var pillDot: Color {
        switch state {
        case .ready: return Midnight.green
        case .building, .queued, .initializing: return Midnight.orange
        case .error: return Midnight.red
        case .canceled, .unknown: return Color.gray
        }
    }
    private var pillText: Color { pillDot }
    private var pillBackground: Color {
        switch state {
        case .ready: return Midnight.greenSoft
        case .building, .queued, .initializing: return Midnight.orangeSoft
        case .error: return Midnight.redSoft
        case .canceled, .unknown: return Color.white.opacity(0.08)
        }
    }
}

struct StatusDot: View {
    let state: DeploymentState
    var body: some View {
        Circle().fill(state.color).frame(width: 9, height: 9)
    }
}

/// Live pulse dot used on project rows — gently scales while active.
struct LiveDot: View {
    let color: Color
    @State private var pulsing = false
    var body: some View {
        Circle().fill(color)
            .frame(width: 9, height: 9)
            .scaleEffect(pulsing ? 1.35 : 1.0)
            .opacity(pulsing ? 0.6 : 1.0)
            .animation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true), value: pulsing)
            .onAppear { pulsing = true }
    }
}

/// 32pt icon tile used at the leading edge of grouped-list rows.
struct RowIcon: View {
    let systemName: String
    var color: Color = Midnight.accent
    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 32, height: 32)
            .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(color))
    }
}

// MARK: - Functional layer: the floating glass tab bar (the ONLY glass)

/// The v7 navigation: a floating glass pill (the single glass surface
/// in the app, HIG functional layer). 62pt high, capsule, ultraThin
/// material over a dark tint, hairline border, soft shadow. Same five
/// tabs/order as v6.1 (Home · Projects · Deploys · Logs · More).
/// Place it with .overlay(alignment: .bottom) — never in a full-screen
/// container over the page (that swallowed taps in v6).
struct GlassTabBar: View {
    @Binding var tab: Tab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Tab.allCases, id: \.self) { item in
                Button {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) { tab = item }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: item.icon)
                            .font(.system(size: 20, weight: .semibold))
                        Text(item.title)
                            .font(.system(size: 10, weight: .semibold))
                        Capsule()
                            .fill(tab == item ? Midnight.accent : Color.clear)
                            .frame(width: 18, height: 3)
                    }
                    .foregroundStyle(tab == item ? Midnight.text : Midnight.secondary)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .padding(.vertical, 8)
                    .padding(.horizontal, 2)
                    .background(Capsule().fill(tab == item ? Midnight.accentSoft : Color.clear))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(.ultraThinMaterial, in: Capsule())
        .background(Capsule().fill(Midnight.card.opacity(0.6)))
        .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 1).allowsHitTesting(false))
        .shadow(color: .black.opacity(0.55), radius: 24, y: 10)
        .padding(.horizontal, 14)
        .padding(.bottom, 12)
        .frame(height: 62 + 12)
    }
}

/// The split-off glass search island from the board (Overview only):
/// a 52pt glass circle, functional layer, opening global search.
struct GlassSearchIsland: View {
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(.ultraThinMaterial, in: Circle())
                .background(Circle().fill(Midnight.card.opacity(0.6)))
                .overlay(Circle().stroke(Color.white.opacity(0.16), lineWidth: 1).allowsHitTesting(false))
                .shadow(color: .black.opacity(0.55), radius: 14, y: 6)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Buttons (flat fills, never glass)

/// Primary action: System Blue fill, white text, 50pt min height.
struct PrimaryButton: View {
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
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Capsule().fill(Midnight.accent))
        }
        .buttonStyle(.plain)
    }
}

/// Secondary action: flat #1C1C1E fill.
struct SecondaryButton: View {
    let title: String
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Midnight.text)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Capsule().fill(Midnight.card))
        }
        .buttonStyle(.plain)
    }
}

/// The log terminal: flat black, mono text. No glass, no sheen.
struct LogTerminal: View {
    let lines: [(String, Color)]
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                Text(line.0).font(.monoBody()).foregroundStyle(line.1)
            }
            HStack { Text("$").font(.monoBody()).foregroundStyle(Midnight.green); Rectangle().fill(Midnight.text).frame(width: 10, height: 18) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Midnight.terminal, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Midnight.separator.opacity(0.5), lineWidth: 1).allowsHitTesting(false))
    }
}

// MARK: - Charts

/// Minimal sparkline used on Overview / Project hero cards.
struct Sparkline: View {
    let points: [Double]
    var color: Color = Midnight.accent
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

/// Seven-bar chart, as on the board's hero cards (3pt radius bars).
struct BarChart: View {
    let values: [Double]
    var color: Color = Midnight.accent
    var highlightLast: Bool = false
    var body: some View {
        HStack(alignment: .bottom, spacing: 6) {
            ForEach(Array(values.enumerated()), id: \.offset) { index, value in
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .fill(highlightLast && index == values.count - 1 ? Midnight.teal : color)
                    .frame(height: max(CGFloat(value) * 56, 6))
            }
        }
        .frame(height: 56)
    }
}

/// Deterministic pseudo-series for a hero metric, so charts are stable
/// between renders. Derived from a seed string (e.g. project name).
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

/// Bar-chart values (0...1) derived from a seed, for the board's 7-bar hero.
func barChartValues(seed: String, count: Int = 7) -> [Double] {
    let points = sparklinePoints(seed: seed, count: count, base: 60)
    let maxValue = points.max() ?? 1
    return points.map { $0 / maxValue }
}

// MARK: - Inputs

/// Flat search field — #1C1C1E fill, no material, no glass.
struct SearchField: View {
    @Binding var text: String
    let placeholder: String
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass").foregroundStyle(Midnight.tertiary)
            TextField(placeholder, text: $text)
                .font(.appBody(17))
                .foregroundStyle(Midnight.text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        }
        .padding(12)
        .background(Midnight.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

/// Flat text-field container for forms (token, env vars).
struct FlatField<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content
            .padding(12)
            .background(Midnight.card2, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
