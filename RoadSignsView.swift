import SwiftUI

struct RoadSignItem: Identifiable {
    let id: String
    let name: String
    let shapeLabel: String
    let meaning: String
    let ruleTip: String
    let fillColor: Color
    let borderColor: Color
    let glyph: String
    let signShape: SignShapeKind

    enum SignShapeKind {
        case octagon
        case triangleDown
        case diamond
        case pentagon
        case circle
        case pennant
        case verticalRect
        case horizontalRect
    }
}

struct RoadSignsView: View {
    @Environment(\.roadRulesBackdrop) private var backdrop

    private let signs: [RoadSignItem] = [
        RoadSignItem(
            id: "stop",
            name: "STOP",
            shapeLabel: "Red Octagon",
            meaning: "Come to a complete stop behind the crosswalk or stop line.",
            ruleTip: "Yield to pedestrians and cross traffic before proceeding.",
            fillColor: Color(red: 0.78, green: 0.14, blue: 0.16),
            borderColor: .white,
            glyph: "STOP",
            signShape: .octagon
        ),
        RoadSignItem(
            id: "yield",
            name: "YIELD",
            shapeLabel: "Downward Triangle",
            meaning: "Slow down and give the right-of-way to cross traffic and pedestrians.",
            ruleTip: "Be ready to stop if needed before entering the intersection or merging.",
            fillColor: Color(red: 0.85, green: 0.18, blue: 0.18),
            borderColor: .white,
            glyph: "YIELD",
            signShape: .triangleDown
        ),
        RoadSignItem(
            id: "school",
            name: "School Zone / Crossing",
            shapeLabel: "Yellow-Green Pentagon",
            meaning: "Alerts drivers that a school zone or school crosswalk is ahead.",
            ruleTip: "Illinois school zone speed limit is 20 mph on school days when children are present.",
            fillColor: Color(red: 0.76, green: 0.86, blue: 0.16),
            borderColor: .black,
            glyph: "figure.walk",
            signShape: .pentagon
        ),
        RoadSignItem(
            id: "warning",
            name: "Warning Sign",
            shapeLabel: "Yellow Diamond",
            meaning: "Warns of curves, intersections, merges, slippery pavement, or changing road conditions.",
            ruleTip: "Slow down and scan ahead carefully.",
            fillColor: Color(red: 0.96, green: 0.76, blue: 0.12),
            borderColor: .black,
            glyph: "exclamationmark.triangle.fill",
            signShape: .diamond
        ),
        RoadSignItem(
            id: "workzone",
            name: "Construction / Work Zone",
            shapeLabel: "Orange Diamond",
            meaning: "Temporary road work, lane shifts, flaggers, or workers ahead.",
            ruleTip: "Fines double or increase steeply in Illinois work zones.",
            fillColor: Color(red: 0.94, green: 0.44, blue: 0.12),
            borderColor: .black,
            glyph: "cone.striped.fill",
            signShape: .diamond
        ),
        RoadSignItem(
            id: "railroad",
            name: "Railroad Crossing",
            shapeLabel: "Round Yellow Sign",
            meaning: "Advance warning that railroad tracks cross the roadway ahead.",
            ruleTip: "Stop 15–50 feet from the nearest rail when signals flash or gates lower.",
            fillColor: Color(red: 0.96, green: 0.76, blue: 0.12),
            borderColor: .black,
            glyph: "R X R",
            signShape: .circle
        ),
        RoadSignItem(
            id: "nopassing",
            name: "No-Passing Zone",
            shapeLabel: "Left-Side Yellow Pennant",
            meaning: "Marks the beginning of a no-passing zone on two-lane highways.",
            ruleTip: "Always posted on the left side of the roadway so it stays visible while passing.",
            fillColor: Color(red: 0.96, green: 0.76, blue: 0.12),
            borderColor: .black,
            glyph: "NO PASS",
            signShape: .pennant
        ),
        RoadSignItem(
            id: "regulatory",
            name: "Regulatory Sign",
            shapeLabel: "White Vertical Rectangle",
            meaning: "States traffic laws such as speed limits, turn bans, or one-way directions.",
            ruleTip: "Black and white signs tell you what you legally must or must not do.",
            fillColor: Color(white: 0.96),
            borderColor: .black,
            glyph: "SPEED",
            signShape: .verticalRect
        ),
        RoadSignItem(
            id: "guide",
            name: "Guide & Highway Info",
            shapeLabel: "Green Horizontal Rectangle",
            meaning: "Shows route numbers, exits, mileage, and upcoming destinations.",
            ruleTip: "Blue rectangles indicate motorist services (food, fuel, hospital); brown indicates parks.",
            fillColor: Color(red: 0.08, green: 0.46, blue: 0.25),
            borderColor: .white,
            glyph: "EXIT",
            signShape: .horizontalRect
        )
    ]

    var body: some View {
        ZStack {
            RoadRulesBackdrop(style: backdrop)

            ScrollView {
                VStack(spacing: 14) {
                    ForEach(signs) { sign in
                        RoadRulesGlassCard(padding: 16) {
                            HStack(alignment: .center, spacing: 16) {
                                signBadge(for: sign)

                                VStack(alignment: .leading, spacing: 5) {
                                    Text(sign.shapeLabel)
                                        .font(RoadRulesType.eyebrow)
                                        .foregroundStyle(backdrop.accent)
                                    Text(sign.name)
                                        .font(RoadRulesType.cardHeading)
                                        .foregroundStyle(RoadRulesPalette.inkPrimary)
                                    Text(sign.meaning)
                                        .font(RoadRulesType.subhead)
                                        .foregroundStyle(RoadRulesPalette.inkSecondary)
                                        .lineSpacing(2)
                                    Text(sign.ruleTip)
                                        .font(RoadRulesType.caption)
                                        .foregroundStyle(RoadRulesPalette.inkMuted)
                                        .lineSpacing(2)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .frame(maxWidth: 740)
                .frame(maxWidth: .infinity)
            }
            .roadRulesInteractiveScroll()
        }
        .navigationTitle("Road Signs & Shapes")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func signBadge(for sign: RoadSignItem) -> some View {
        ZStack {
            switch sign.signShape {
            case .octagon:
                OctagonShape()
                    .fill(sign.fillColor)
                    .overlay(OctagonShape().stroke(sign.borderColor, lineWidth: 2))
            case .triangleDown:
                InvertedTriangleShape()
                    .fill(sign.fillColor)
                    .overlay(InvertedTriangleShape().stroke(sign.borderColor, lineWidth: 2))
            case .diamond:
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(sign.fillColor)
                    .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(sign.borderColor, lineWidth: 1.5))
                    .frame(width: 44, height: 44)
                    .rotationEffect(.degrees(45))
            case .pentagon:
                PentagonHouseShape()
                    .fill(sign.fillColor)
                    .overlay(PentagonHouseShape().stroke(sign.borderColor, lineWidth: 1.5))
            case .circle:
                Circle()
                    .fill(sign.fillColor)
                    .overlay(Circle().stroke(sign.borderColor, lineWidth: 1.5))
            case .pennant:
                PennantShape()
                    .fill(sign.fillColor)
                    .overlay(PennantShape().stroke(sign.borderColor, lineWidth: 1.5))
            case .verticalRect:
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(sign.fillColor)
                    .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(sign.borderColor, lineWidth: 1.5))
                    .frame(width: 46, height: 58)
            case .horizontalRect:
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(sign.fillColor)
                    .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(sign.borderColor, lineWidth: 1.5))
                    .frame(width: 60, height: 42)
            }

            if sign.glyph.contains(".") {
                Image(systemName: sign.glyph)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(sign.borderColor)
            } else {
                Text(sign.glyph)
                    .font(.system(size: 10.5, weight: .heavy, design: .rounded))
                    .foregroundStyle(sign.borderColor)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(width: 64, height: 64)
        .shadow(color: .black.opacity(0.25), radius: 6, y: 3)
    }
}

private struct OctagonShape: Shape {
    func path(in rect: CGRect) -> Path {
        let c: CGFloat = 0.2929
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * c, y: 0))
        p.addLine(to: CGPoint(x: w * (1 - c), y: 0))
        p.addLine(to: CGPoint(x: w, y: h * c))
        p.addLine(to: CGPoint(x: w, y: h * (1 - c)))
        p.addLine(to: CGPoint(x: w * (1 - c), y: h))
        p.addLine(to: CGPoint(x: w * c, y: h))
        p.addLine(to: CGPoint(x: 0, y: h * (1 - c)))
        p.addLine(to: CGPoint(x: 0, y: h * c))
        p.closeSubpath()
        return p
    }
}

private struct InvertedTriangleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + 3, y: rect.minY + 6))
        p.addLine(to: CGPoint(x: rect.maxX - 3, y: rect.minY + 6))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY - 4))
        p.closeSubpath()
        return p
    }
}

private struct PentagonHouseShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY + 4))
        p.addLine(to: CGPoint(x: rect.maxX - 4, y: rect.height * 0.42))
        p.addLine(to: CGPoint(x: rect.maxX - 10, y: rect.maxY - 4))
        p.addLine(to: CGPoint(x: rect.minX + 10, y: rect.maxY - 4))
        p.addLine(to: CGPoint(x: rect.minX + 4, y: rect.height * 0.42))
        p.closeSubpath()
        return p
    }
}

private struct PennantShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + 4, y: rect.height * 0.16))
        p.addLine(to: CGPoint(x: rect.maxX - 2, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.minX + 4, y: rect.height * 0.84))
        p.closeSubpath()
        return p
    }
}
