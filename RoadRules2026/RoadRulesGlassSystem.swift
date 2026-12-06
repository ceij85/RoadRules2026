import SwiftUI

// MARK: - Road Rules 2026 Optical Liquid Glass Design System
// Mirrors Chambers' clear Liquid Glass architecture with highway-sapphire,
// twilight, emerald-route, and daylight-paper optical surfaces.

enum RoadRulesBackdropStyle: String, CaseIterable, Identifiable {
    case cobaltHorizon = "Cobalt Horizon"
    case midnightRoute = "Midnight Route"
    case emeraldSign = "Emerald Route"
    case daylightPaper = "Daylight Paper"

    var id: String { rawValue }

    var prefersLightAppearance: Bool {
        self == .daylightPaper
    }

    var accent: Color {
        switch self {
        case .cobaltHorizon: return Color(red: 0.44, green: 0.74, blue: 1.00)
        case .midnightRoute: return Color(red: 0.56, green: 0.76, blue: 1.00)
        case .emeraldSign:   return Color(red: 0.36, green: 0.86, blue: 0.68)
        case .daylightPaper: return Color(red: 0.11, green: 0.34, blue: 0.66)
        }
    }

    var secondaryGlow: Color {
        switch self {
        case .cobaltHorizon: return Color(red: 0.25, green: 0.58, blue: 0.98)
        case .midnightRoute: return Color(red: 0.36, green: 0.44, blue: 0.90)
        case .emeraldSign:   return Color(red: 0.16, green: 0.62, blue: 0.58)
        case .daylightPaper: return Color(red: 0.68, green: 0.80, blue: 0.96)
        }
    }
}

private struct RoadRulesBackdropEnvKey: EnvironmentKey {
    static let defaultValue: RoadRulesBackdropStyle = .cobaltHorizon
}

extension EnvironmentValues {
    var roadRulesBackdrop: RoadRulesBackdropStyle {
        get { self[RoadRulesBackdropEnvKey.self] }
        set { self[RoadRulesBackdropEnvKey.self] = newValue }
    }
}

enum RoadRulesPalette {
    static var inkPrimary: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.965, green: 0.965, blue: 0.955, alpha: 1.0)
                : UIColor(red: 0.080, green: 0.088, blue: 0.110, alpha: 1.0)
        })
    }

    static var inkSecondary: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.820, green: 0.855, blue: 0.910, alpha: 1.0)
                : UIColor(red: 0.240, green: 0.265, blue: 0.310, alpha: 1.0)
        })
    }

    static var inkMuted: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.640, green: 0.680, blue: 0.750, alpha: 1.0)
                : UIColor(red: 0.430, green: 0.455, blue: 0.500, alpha: 1.0)
        })
    }

    static var verified: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.360, green: 0.850, blue: 0.640, alpha: 1.0)
                : UIColor(red: 0.090, green: 0.480, blue: 0.310, alpha: 1.0)
        })
    }

    static var caution: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.960, green: 0.740, blue: 0.340, alpha: 1.0)
                : UIColor(red: 0.680, green: 0.390, blue: 0.070, alpha: 1.0)
        })
    }

    static var danger: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.960, green: 0.450, blue: 0.450, alpha: 1.0)
                : UIColor(red: 0.750, green: 0.160, blue: 0.160, alpha: 1.0)
        })
    }

    static var glassWellFill: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(white: 1.0, alpha: 0.055)
                : UIColor(white: 1.0, alpha: 0.46)
        })
    }

    static var glassWellBorder: Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(white: 1.0, alpha: 0.18)
                : UIColor(red: 0.09, green: 0.11, blue: 0.15, alpha: 0.13)
        })
    }
}

enum RoadRulesType {
    static let displayTitle = Font.system(size: 30, weight: .bold, design: .rounded)
    static let sectionTitle = Font.system(size: 21, weight: .semibold, design: .rounded)
    static let cardHeading  = Font.system(size: 17, weight: .semibold, design: .rounded)
    static let body         = Font.system(size: 16, weight: .regular, design: .default)
    static let bodyMedium   = Font.system(size: 16, weight: .medium, design: .default)
    static let subhead      = Font.system(size: 14, weight: .medium, design: .default)
    static let caption      = Font.system(size: 12.5, weight: .medium, design: .default)
    static let eyebrow      = Font.system(size: 11, weight: .semibold, design: .default)
}

// MARK: - Atmospheric Refraction Backdrop

struct RoadRulesBackdrop: View {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    let style: RoadRulesBackdropStyle
    var customTintColors: [Color]? = nil

    var body: some View {
        ZStack {
            if let custom = customTintColors, custom.count >= 2 {
                LinearGradient(
                    colors: custom,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                if !reduceTransparency {
                    RadialGradient(
                        colors: [Color.white.opacity(0.24), .clear],
                        center: .topTrailing,
                        startRadius: 20,
                        endRadius: 620
                    )
                    RadialGradient(
                        colors: [Color.black.opacity(0.26), .clear],
                        center: .bottom,
                        startRadius: 80,
                        endRadius: 720
                    )
                }
            } else {
                switch style {
                case .cobaltHorizon:
                    LinearGradient(
                        colors: [
                            Color(red: 0.042, green: 0.115, blue: 0.305),
                            Color(red: 0.088, green: 0.245, blue: 0.545),
                            Color(red: 0.030, green: 0.085, blue: 0.225)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                case .midnightRoute:
                    LinearGradient(
                        colors: [
                            Color(red: 0.032, green: 0.042, blue: 0.085),
                            Color(red: 0.075, green: 0.098, blue: 0.190),
                            Color(red: 0.025, green: 0.032, blue: 0.068)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                case .emeraldSign:
                    LinearGradient(
                        colors: [
                            Color(red: 0.025, green: 0.115, blue: 0.125),
                            Color(red: 0.055, green: 0.235, blue: 0.240),
                            Color(red: 0.020, green: 0.078, blue: 0.095)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                case .daylightPaper:
                    LinearGradient(
                        colors: [
                            Color(red: 0.960, green: 0.968, blue: 0.985),
                            Color(red: 0.905, green: 0.930, blue: 0.975),
                            Color(red: 0.945, green: 0.958, blue: 0.980)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }

                if !reduceTransparency {
                    RadialGradient(
                        colors: [style.secondaryGlow.opacity(style.prefersLightAppearance ? 0.34 : 0.48), .clear],
                        center: .topTrailing,
                        startRadius: 20,
                        endRadius: 640
                    )
                    RadialGradient(
                        colors: [style.accent.opacity(style.prefersLightAppearance ? 0.18 : 0.32), .clear],
                        center: .bottomLeading,
                        startRadius: 30,
                        endRadius: 620
                    )
                    GeometryReader { proxy in
                        let w = proxy.size.width
                        let h = proxy.size.height
                        let isLight = style.prefersLightAppearance
                        ZStack {
                            LinearGradient(
                                colors: [
                                    .clear,
                                    style.accent.opacity(isLight ? 0.14 : 0.24),
                                    Color.white.opacity(isLight ? 0.16 : 0.08),
                                    .clear
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            .frame(width: max(w, h) * 1.45, height: max(w, h) * 0.25)
                            .rotationEffect(.degrees(-22))
                            .position(x: w * 0.54, y: h * 0.34)
                            .blur(radius: 36)

                            Circle()
                                .strokeBorder(
                                    LinearGradient(
                                        colors: [
                                            Color.white.opacity(isLight ? 0.28 : 0.14),
                                            style.accent.opacity(isLight ? 0.16 : 0.22),
                                            .clear
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottom
                                    ),
                                    lineWidth: 1.4
                                )
                                .frame(width: min(w, h) * 1.15, height: min(w, h) * 1.15)
                                .position(x: w * 0.82, y: h * 0.18)
                                .blur(radius: 2)
                        }
                    }
                    .allowsHitTesting(false)
                }
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Optical Liquid Glass Containers & Cards

struct RoadRulesGlassContainer<Content: View>: View {
    let spacing: CGFloat
    @ViewBuilder let content: () -> Content

    init(spacing: CGFloat = 10, @ViewBuilder content: @escaping () -> Content) {
        self.spacing = spacing
        self.content = content
    }

    var body: some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: spacing) {
                content()
            }
        } else {
            content()
        }
    }
}

struct RoadRulesGlassCard<Content: View>: View {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.colorScheme) private var colorScheme

    let accentBorder: Color?
    let padding: CGFloat
    let cornerRadius: CGFloat
    let interactive: Bool
    @ViewBuilder let content: () -> Content

    init(
        accentBorder: Color? = nil,
        padding: CGFloat = 16,
        cornerRadius: CGFloat = 22,
        interactive: Bool = false,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.accentBorder = accentBorder
        self.padding = padding
        self.cornerRadius = cornerRadius
        self.interactive = interactive
        self.content = content
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let isLight = colorScheme == .light

        if reduceTransparency || contrast == .increased {
            content()
                .padding(padding)
                .background(
                    shape.fill(isLight ? Color.white : Color(red: 0.085, green: 0.110, blue: 0.165))
                )
                .overlay(
                    shape.strokeBorder(
                        accentBorder ?? (isLight ? Color.black.opacity(0.14) : Color.white.opacity(0.24)),
                        lineWidth: 0.9
                    )
                )
        } else if #available(iOS 26.0, *) {
            let glass: Glass = {
                var base: Glass = accentBorder != nil
                    ? .clear.tint(accentBorder!.opacity(isLight ? 0.11 : 0.09))
                    : .clear
                if interactive { base = base.interactive() }
                return base
            }()

            content()
                .padding(padding)
                .glassEffect(glass, in: shape)
                .overlay(
                    shape.strokeBorder(
                        LinearGradient(
                            colors: [
                                (accentBorder ?? Color.white).opacity(isLight ? 0.68 : 0.54),
                                Color.white.opacity(isLight ? 0.22 : 0.12),
                                (isLight ? Color.black : Color.white).opacity(0.06)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.75
                    )
                )
                .overlay(
                    shape.inset(by: 0.9)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(isLight ? 0.55 : 0.26),
                                    Color.clear
                                ],
                                startPoint: .top,
                                endPoint: .center
                            ),
                            lineWidth: 0.5
                        )
                        .allowsHitTesting(false)
                )
                .shadow(
                    color: Color.black.opacity(isLight ? 0.08 : 0.26),
                    radius: 18,
                    x: 0,
                    y: 9
                )
        } else {
            content()
                .padding(padding)
                .background(
                    shape
                        .fill(.ultraThinMaterial)
                        .overlay(
                            shape.fill(isLight ? Color.white.opacity(0.72) : Color.white.opacity(0.06))
                        )
                )
                .overlay(
                    shape.strokeBorder(
                        accentBorder?.opacity(0.45) ?? (isLight ? Color.black.opacity(0.12) : Color.white.opacity(0.22)),
                        lineWidth: 0.75
                    )
                )
        }
    }
}

struct RoadRulesGlassActionModifier: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.roadRulesBackdrop) private var backdrop

    let prominent: Bool
    let tint: Color?
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let activeTint = tint ?? backdrop.accent
        let isLight = colorScheme == .light

        if reduceTransparency {
            content
                .background(shape.fill(prominent ? activeTint : (isLight ? Color.white : Color(red: 0.10, green: 0.13, blue: 0.20))))
                .overlay(shape.strokeBorder(prominent ? activeTint : RoadRulesPalette.glassWellBorder, lineWidth: 0.8))
        } else if #available(iOS 26.0, *) {
            content
                .glassEffect(
                    prominent
                        ? .clear.tint(activeTint.opacity(isLight ? 0.68 : 0.40)).interactive()
                        : (tint != nil ? .clear.tint(activeTint.opacity(isLight ? 0.14 : 0.12)).interactive() : .clear.interactive()),
                    in: shape
                )
                .overlay(
                    shape.strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(isLight ? 0.68 : 0.44),
                                (prominent ? activeTint : Color.white).opacity(0.12)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.65
                    )
                )
        } else {
            content
                .background(
                    shape.fill(.ultraThinMaterial)
                        .overlay(shape.fill(prominent ? activeTint.opacity(0.85) : RoadRulesPalette.glassWellFill))
                )
                .overlay(shape.strokeBorder(activeTint.opacity(0.30), lineWidth: 0.75))
        }
    }
}

extension View {
    func roadRulesGlassAction(prominent: Bool = false, tint: Color? = nil, cornerRadius: CGFloat = 999) -> some View {
        modifier(RoadRulesGlassActionModifier(prominent: prominent, tint: tint, cornerRadius: cornerRadius))
    }

    @ViewBuilder
    func roadRulesInteractiveScroll() -> some View {
        if #available(iOS 26.0, *) {
            self
                .scrollContentBackground(.hidden)
                .scrollEdgeEffectStyle(.soft, for: .all)
        } else {
            self.scrollContentBackground(.hidden)
        }
    }
}

struct RoadRulesGlassPill: View {
    let text: String
    let tint: Color

    var body: some View {
        Text(text)
            .font(RoadRulesType.caption.weight(.semibold))
            .monospacedDigit()
            .foregroundStyle(tint)
            .lineLimit(1)
            .fixedSize(horizontal: true, vertical: false)
            .padding(.horizontal, 11)
            .padding(.vertical, 5)
            .background {
                if #available(iOS 26.0, *) {
                    Capsule()
                        .fill(.clear)
                        .glassEffect(.clear.tint(tint.opacity(0.14)), in: Capsule())
                        .overlay(Capsule().strokeBorder(tint.opacity(0.34), lineWidth: 0.6))
                } else {
                    Capsule()
                        .fill(tint.opacity(0.16))
                        .overlay(Capsule().strokeBorder(tint.opacity(0.32), lineWidth: 0.75))
                }
            }
    }
}

struct RoadRulesEyebrow: View {
    @Environment(\.roadRulesBackdrop) private var backdrop
    let text: String

    var body: some View {
        Text(text.uppercased())
            .font(RoadRulesType.eyebrow)
            .tracking(1.1)
            .foregroundStyle(backdrop.accent)
            .lineLimit(1)
    }
}

// MARK: - Road Rules Highway Shield Liquid Glass Emblem

struct RoadRulesEmblem: View {
    var size: CGFloat = 48

    var body: some View {
        let corner = size * 0.25
        let shape = RoundedRectangle(cornerRadius: corner, style: .continuous)

        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.05, green: 0.14, blue: 0.34),
                    Color(red: 0.02, green: 0.07, blue: 0.18)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            RadialGradient(
                colors: [Color(red: 0.35, green: 0.66, blue: 1.00).opacity(0.38), .clear],
                center: .top,
                startRadius: 2,
                endRadius: size * 0.85
            )
            Image(systemName: "road.lanes")
                .font(.system(size: size * 0.44, weight: .semibold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.white, Color(red: 0.66, green: 0.85, blue: 1.0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: Color(red: 0.44, green: 0.74, blue: 1.0).opacity(0.45), radius: size * 0.08)
        }
        .frame(width: size, height: size)
        .clipShape(shape)
        .overlay(
            shape.strokeBorder(
                LinearGradient(
                    colors: [Color.white.opacity(0.50), Color.white.opacity(0.12)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: max(1.0, size * 0.025)
            )
        )
        .shadow(color: .black.opacity(0.32), radius: size * 0.14, y: size * 0.06)
    }
}
