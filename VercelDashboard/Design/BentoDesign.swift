import SwiftUI

// MARK: - Concept C · Bento Ops, v6 glass design language
// Layout is EXACTLY v5 (approved relayout board: "Bento Ops — Modular
// tiles · Warm graphite · Visual overview"). The design language on top
// of it is now glass SwiftUI: frosted materials, warm tints, hairline
// light borders, top sheen, soft shadows — a floating glass pill tab
// bar instead of the solid bottom bar. Same tokens, same type, same
// tile sizes / grids / page structure as v5. No pink, no Obsidian
// Glass black/pink look.
//   Background #121110 · Surface #1E1C1A · Surface 2 #2A2724
//   Border #35312D · Text #FFF8EE · Muted #B8AEA0
//   Accent — Amber #FFB224 · Accent 2 — Peach #FF7A59
//   Success #6EE7A0 · Warning #FFB224 (same as accent)
// Type: Manrope Bold, rounded feel, sentence case everywhere (no all-caps
// kickers inside the app). Amber = attention, Peach = secondary action.
// Original design — no code, assets, or branding from any other app.

enum Bento {
    static let background = Color(red: 0.071, green: 0.067, blue: 0.063) // #121110
    static let surface = Color(red: 0.118, green: 0.110, blue: 0.102) // #1E1C1A
    static let surface2 = Color(red: 0.165, green: 0.153, blue: 0.141) // #2A2724
    static let border = Color(red: 0.208, green: 0.192, blue: 0.176) // #35312D
    static let text = Color(red: 1.0, green: 0.973, blue: 0.933) // #FFF8EE
    static let muted = Color(red: 0.722, green: 0.682, blue: 0.627) // #B8AEA0
    static let faint = Color(red: 0.722, green: 0.682, blue: 0.627).opacity(0.55)
    static let amber = Color(red: 1.0, green: 0.698, blue: 0.141) // #FFB224
    static let amberSoft = Color(red: 1.0, green: 0.698, blue: 0.141).opacity(0.16)
    static let peach = Color(red: 1.0, green: 0.478, blue: 0.349) // #FF7A59
    static let peachSoft = Color(red: 1.0, green: 0.478, blue: 0.349).opacity(0.16)
    static let success = Color(red: 0.431, green: 0.906, blue: 0.627) // #6EE7A0
    static let successSoft = Color(red: 0.431, green: 0.906, blue: 0.627).opacity(0.14)
    static let warning = Color(red: 1.0, green: 0.698, blue: 0.141) // #FFB224
    static let red = Color(red: 1.0, green: 0.420, blue: 0.369) // warm failure red
    static let redSoft = Color(red: 1.0, green: 0.420, blue: 0.369).opacity(0.14)
    static let link = Color(red: 1.0, green: 0.698, blue: 0.141) // amber links in C
    static let tileDark = Color(red: 0.094, green: 0.082, blue: 0.075) // #171512 log tile

    // Glass tokens — warm/amber-tinted frost, never pink, never blue.
    /// Hairline light border drawn over every glass surface.
    static let glassBorder = Color.white.opacity(0.16)
    static let glassBorderStrong = Color.white.opacity(0.28)
    /// Warm tint laid behind the frosted material, so glass reads warm.
    static let glassTint = Color(red: 0.118, green: 0.110, blue: 0.102).opacity(0.5)
    static let glassTintStrong = Color(red: 0.165, green: 0.153, blue: 0.141).opacity(0.6)
    /// Top sheen every glass surface carries (drawn over the surface,
    /// under nothing — it is 7% white at most, so text stays readable).
    static let glassSheen = LinearGradient(
        colors: [Color.white.opacity(0.07), Color.white.opacity(0.0)],
        startPoint: .top, endPoint: .center
    )
    static let glassSheenStrong = LinearGradient(
        colors: [Color.white.opacity(0.22), Color.white.opacity(0.0)],
        startPoint: .topLeading, endPoint: .center
    )
}

extension Font {
    /// Rounded bold display type (Manrope Bold feel via the rounded system face).
    static func bentoTitle(_ size: CGFloat = 30) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }
    static func bentoBody(_ size: CGFloat = 15) -> Font {
        .system(size: size, weight: .regular, design: .rounded)
    }
    static func bentoLabel(_ size: CGFloat = 13) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }
    static func bentoNumber(_ size: CGFloat = 28) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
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

// MARK: - Glass modifiers

extension View {
    /// A frosted glass surface: SwiftUI material clipped to the shape,
    /// a warm tint behind it (so the frost reads warm graphite, not
    /// grey), a hairline light border and a faint top sheen.
    /// v6.1 tap fix: the border + sheen overlays are NOT hit-testable —
    /// they are decoration drawn over the content, and a filled shape
    /// overlay on top of a Button / TextField swallows its taps. Never
    /// remove the .allowsHitTesting(false) calls below.
    /// Modifier order matters: the material is the first background
    /// (directly behind the content), the tint sits behind the material.
    func glassSurface(
        cornerRadius: CGFloat = 20,
        tint: Color = Bento.glassTint,
        material: Material = .ultraThinMaterial
    ) -> some View {
        self
            .background(material, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .background(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous).fill(tint))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Bento.glassBorder, lineWidth: 1)
                    .allowsHitTesting(false)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Bento.glassSheen)
                    .allowsHitTesting(false)
            )
    }

    /// A frosted glass capsule (chips, pill buttons). Selected = frosted
    /// amber glass with a brighter hairline; unselected = warm glass.
    @ViewBuilder
    func glassCapsule(selected: Bool) -> some View {
        if selected {
            self
                .background(.thinMaterial, in: Capsule())
                .background(Capsule().fill(Bento.amber))
                .overlay(Capsule().stroke(Color.white.opacity(0.30), lineWidth: 1).allowsHitTesting(false))
                .overlay(Capsule().fill(Bento.glassSheen).allowsHitTesting(false))
        } else {
            self
                .background(.ultraThinMaterial, in: Capsule())
                .background(Capsule().fill(Bento.surface.opacity(0.5)))
                .overlay(Capsule().stroke(Bento.glassBorder, lineWidth: 1).allowsHitTesting(false))
        }
    }

    /// A frosted glass circle (header icon buttons).
    func glassCircle() -> some View {
        self
            .background(.ultraThinMaterial, in: Circle())
            .background(Circle().fill(Bento.surface.opacity(0.5)))
            .overlay(Circle().stroke(Bento.glassBorder, lineWidth: 1).allowsHitTesting(false))
    }
}

// MARK: - Background

/// Warm graphite canvas with a faint warm (amber) glow at the top and a
/// soft peach glow at the bottom. In a sheet (isPresented) the canvas
/// turns translucent instead: frosted material + a warm veil, so sheets
/// and modals read as glass over the page behind them while text stays
/// readable.
struct BentoBackground: View {
    @Environment(\.isPresented) private var isPresented

    var body: some View {
        if isPresented {
            ZStack {
                Color.clear
                Bento.background.opacity(0.62)
                RadialGradient(
                    colors: [Bento.amber.opacity(0.12), Color.clear],
                    center: .top,
                    startRadius: 40,
                    endRadius: 520
                )
            }
            .ignoresSafeArea()
            .background(.ultraThinMaterial)
        } else {
            ZStack {
                Bento.background.ignoresSafeArea()
                RadialGradient(
                    colors: [Bento.amber.opacity(0.10), Color.clear],
                    center: .top,
                    startRadius: 40,
                    endRadius: 520
                )
                .ignoresSafeArea()
                RadialGradient(
                    colors: [Bento.peach.opacity(0.05), Color.clear],
                    center: .bottomTrailing,
                    startRadius: 40,
                    endRadius: 480
                )
                .ignoresSafeArea()
            }
        }
    }
}

// MARK: - Floating glass pill tab bar

/// The v6 navigation: a floating glass pill (thinMaterial, warm tint,
/// hairline border, soft shadow) with a spring tab switch and an amber
/// active indicator — amber pill behind the active tab, amber dot under
/// its label. Same five tabs and order as v5 (Home · Projects · Deploys ·
/// Logs · More); only the bar itself changed, not the layout behind it.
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
                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                        Capsule()
                            .fill(tab == item ? Bento.amber : Color.clear)
                            .frame(width: 18, height: 3)
                    }
                    .foregroundStyle(tab == item ? Bento.text : Bento.faint)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .padding(.horizontal, 2)
                    .background(Capsule().fill(tab == item ? Bento.amberSoft : Color.clear))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(.thinMaterial, in: Capsule())
        .background(Capsule().fill(Bento.surface.opacity(0.55)))
        .overlay(Capsule().stroke(Color.white.opacity(0.18), lineWidth: 1).allowsHitTesting(false))
        .overlay(Capsule().fill(Bento.glassSheen).allowsHitTesting(false))
        .shadow(color: .black.opacity(0.45), radius: 24, y: 10)
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
    }
}

// MARK: - Tiles

/// The base Bento tile — now frosted glass. Same sizes and grid
/// arrangement as v5 (sizes are set by the caller, never by the tile).
/// Highlighted tiles keep their amber hero fill, frosted over with
/// thinMaterial + a bright top sheen, so they read as amber glass.
struct BentoTile<Content: View>: View {
    var highlighted: Bool = false
    let content: Content
    init(highlighted: Bool = false, @ViewBuilder content: () -> Content) {
        self.highlighted = highlighted
        self.content = content()
    }
    var body: some View {
        if highlighted {
            content
                .padding(16)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Bento.amber))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.white.opacity(0.30), lineWidth: 1).allowsHitTesting(false))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Bento.glassSheenStrong).allowsHitTesting(false))
                .shadow(color: Bento.amber.opacity(0.35), radius: 16, y: 6)
        } else {
            content
                .padding(16)
                .glassSurface()
                .shadow(color: .black.opacity(0.35), radius: 14, y: 6)
        }
    }
}

/// Small sentence-case tile label with an optional trailing view.
struct TileLabel: View {
    let text: String
    var color: Color = Bento.muted
    var body: some View {
        Text(text)
            .font(.bentoLabel(12))
            .foregroundStyle(color)
    }
}

// MARK: - Status

struct StatusLabel: View {
    let text: String
    var dot: Color? = Bento.success
    var body: some View {
        HStack(spacing: 8) {
            if let dot { Circle().fill(dot).frame(width: 8, height: 8) }
            Text(text)
                .font(.bentoLabel(12))
                .foregroundStyle(Bento.muted)
        }
    }
}

/// Bento status pill in glass style: sentence-case label, tinted
/// background with a hairline border in the same tint.
/// Ready = success green, building = amber, error = warm red, rest = grey.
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
        .overlay(Capsule().stroke(pillText.opacity(0.35), lineWidth: 1).allowsHitTesting(false))
    }

    private var pillDot: Color {
        switch state {
        case .ready: return Bento.success
        case .building, .queued, .initializing: return Bento.amber
        case .error: return Bento.red
        case .canceled, .unknown: return Color.gray
        }
    }
    private var pillText: Color {
        switch state {
        case .ready: return Bento.success
        case .building, .queued, .initializing: return Bento.amber
        case .error: return Bento.red
        case .canceled, .unknown: return Color.gray
        }
    }
    private var pillBackground: Color {
        switch state {
        case .ready: return Bento.successSoft
        case .building, .queued, .initializing: return Bento.amberSoft
        case .error: return Bento.redSoft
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

/// Live pulse dot used on project tiles — gently scales while active.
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
            .shadow(color: color.opacity(0.7), radius: 6)
    }
}

struct SectionHeader: View {
    let title: String
    var trailing: String? = nil
    var body: some View {
        HStack {
            Text(title).font(.bentoLabel(14)).foregroundStyle(Bento.muted)
            Spacer()
            if let trailing { Text(trailing).font(.bentoBody(13)).foregroundStyle(Bento.faint) }
        }
        .padding(.horizontal, 4)
    }
}

/// Expiry / verification ring for domain tiles. Full ring = verified.
struct ExpiryRing: View {
    var fraction: Double // 0...1
    var color: Color = Bento.success
    var body: some View {
        ZStack {
            Circle().stroke(Bento.border, lineWidth: 5)
            Circle()
                .trim(from: 0, to: CGFloat(max(0, min(1, fraction))))
                .stroke(color, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .frame(width: 44, height: 44)
    }
}

// MARK: - Buttons

/// Primary action: amber fill, dark warm text (board: amber = attention),
/// now with a bright hairline and a top sheen so it reads as amber glass.
struct AmberPillButton: View {
    let title: String
    var systemImage: String = "arrow.right"
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Text(title).font(.system(size: 17, weight: .bold, design: .rounded))
                Image(systemName: systemImage).font(.system(size: 15, weight: .bold))
            }
            .foregroundStyle(Bento.background)
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
            .background(Capsule().fill(Bento.amber))
            .overlay(Capsule().stroke(Color.white.opacity(0.25), lineWidth: 1).allowsHitTesting(false))
            .shadow(color: Bento.amber.opacity(0.35), radius: 16, y: 6)
        }
        .buttonStyle(.plain)
    }
}

/// Secondary action: frosted glass capsule button.
struct BentoPillButton: View {
    let title: String
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(Bento.text)
                .padding(.horizontal, 20)
                .padding(.vertical, 11)
                .glassCapsule(selected: false)
        }
        .buttonStyle(.plain)
    }
}

/// Peach secondary-action button (board: peach = secondary action),
/// with a bright hairline and top sheen.
struct PeachPillButton: View {
    let title: String
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(Bento.background)
                .padding(.horizontal, 20)
                .padding(.vertical, 11)
                .background(Capsule().fill(Bento.peach))
                .overlay(Capsule().stroke(Color.white.opacity(0.25), lineWidth: 1).allowsHitTesting(false))
        }
        .buttonStyle(.plain)
    }
}

/// The log terminal, framed as one big frosted glass tile.
struct LogTile: View {
    let lines: [(String, Color)]
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                Text(line.0).font(.monoBody()).foregroundStyle(line.1)
            }
            HStack { Text("$").font(.monoBody()).foregroundStyle(Bento.success); Rectangle().fill(Bento.text).frame(width: 10, height: 18) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .glassSurface(tint: Bento.tileDark.opacity(0.65), material: .thinMaterial)
    }
}

// MARK: - Charts

/// Minimal sparkline used on Overview / Project hero tiles.
struct Sparkline: View {
    let points: [Double]
    var color: Color = Bento.amber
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

/// Frosted glass search field.
struct SearchField: View {
    @Binding var text: String
    let placeholder: String
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass").foregroundStyle(Bento.faint)
            TextField(placeholder, text: $text)
                .font(.system(size: 15, design: .rounded))
                .foregroundStyle(Bento.text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        }
        .padding(12)
        .glassSurface(cornerRadius: 16, tint: Bento.surface2.opacity(0.55))
    }
}
