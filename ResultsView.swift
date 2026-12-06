import SwiftUI

struct ResultsView: View {
    @Environment(\.roadRulesBackdrop) private var backdrop

    let score: Int
    let totalQuestions: Int
    let restartQuiz: () -> Void

    @AppStorage("bestScore") private var bestScore = 0
    @AppStorage("testsTaken") private var testsTaken = 0
    @AppStorage("lastScore") private var lastScore = 0
    @AppStorage("totalScore") private var totalScore = 0
    @State private var recordedResult = false

    private var percentage: Int {
        guard totalQuestions > 0 else { return 0 }
        return Int((Double(score) / Double(totalQuestions)) * 100)
    }

    private var passedPermitThreshold: Bool {
        percentage >= 80
    }

    private var letterGrade: String {
        switch percentage {
        case 90...100: return "A"
        case 80..<90:  return "B"
        case 70..<80:  return "C"
        case 60..<70:  return "D"
        default:       return "F"
        }
    }

    private var gradeAccent: Color {
        switch letterGrade {
        case "A", "B": return RoadRulesPalette.verified
        case "C":      return RoadRulesPalette.caution
        default:       return RoadRulesPalette.danger
        }
    }

    private var gradeBackdropColors: [Color] {
        switch letterGrade {
        case "A": return [Color(red: 0.04, green: 0.24, blue: 0.20), Color(red: 0.08, green: 0.36, blue: 0.30), Color(red: 0.03, green: 0.12, blue: 0.12)]
        case "B": return [Color(red: 0.04, green: 0.14, blue: 0.34), Color(red: 0.10, green: 0.30, blue: 0.58), Color(red: 0.03, green: 0.09, blue: 0.24)]
        case "C": return [Color(red: 0.24, green: 0.16, blue: 0.04), Color(red: 0.36, green: 0.23, blue: 0.05), Color(red: 0.14, green: 0.09, blue: 0.03)]
        default:  return [Color(red: 0.26, green: 0.06, blue: 0.08), Color(red: 0.38, green: 0.10, blue: 0.12), Color(red: 0.12, green: 0.03, blue: 0.04)]
        }
    }

    var body: some View {
        ZStack {
            RoadRulesBackdrop(style: backdrop, customTintColors: gradeBackdropColors)

            ScrollView {
                VStack(spacing: 20) {
                    RoadRulesGlassCard(accentBorder: gradeAccent.opacity(0.55), padding: 24) {
                        VStack(spacing: 18) {
                            RoadRulesGlassPill(
                                text: passedPermitThreshold ? "Permit Ready · 80%+ Target Met" : "Keep Practicing · Aim for 80%+",
                                tint: gradeAccent
                            )

                            ZStack {
                                Circle()
                                    .stroke(Color.white.opacity(0.16), lineWidth: 10)
                                Circle()
                                    .trim(from: 0, to: CGFloat(percentage) / 100.0)
                                    .stroke(gradeAccent, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                                    .rotationEffect(.degrees(-90))

                                VStack(spacing: 2) {
                                    Text("\(percentage)%")
                                        .font(.system(size: 38, weight: .bold, design: .rounded))
                                        .monospacedDigit()
                                        .foregroundStyle(Color.white)
                                    Text("Grade \(letterGrade)")
                                        .font(RoadRulesType.subhead.weight(.semibold))
                                        .foregroundStyle(gradeAccent)
                                }
                            }
                            .frame(width: 156, height: 156)

                            Text("\(score) of \(totalQuestions) correct")
                                .font(RoadRulesType.sectionTitle)
                                .monospacedDigit()
                                .foregroundStyle(Color.white)
                        }
                        .frame(maxWidth: .infinity)
                    }

                    RoadRulesGlassCard(padding: 16) {
                        HStack(spacing: 0) {
                            summaryColumn(label: "Best", value: "\(bestScore)%")
                            Rectangle().fill(Color.white.opacity(0.16)).frame(width: 1, height: 32)
                            summaryColumn(label: "Last", value: "\(lastScore)%")
                            Rectangle().fill(Color.white.opacity(0.16)).frame(width: 1, height: 32)
                            summaryColumn(label: "Tests", value: "\(testsTaken)")
                        }
                    }

                    RoadRulesGlassContainer(spacing: 12) {
                        VStack(spacing: 12) {
                            Button {
                                restartQuiz()
                            } label: {
                                HStack {
                                    Image(systemName: "sparkles")
                                    Text("Generate New Practice Test")
                                    Spacer()
                                    Image(systemName: "arrow.right")
                                }
                                .font(RoadRulesType.bodyMedium.weight(.semibold))
                                .foregroundStyle(Color.white)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 14)
                                .frame(maxWidth: .infinity)
                                .roadRulesGlassAction(prominent: true, tint: gradeAccent, cornerRadius: 16)
                            }
                            .buttonStyle(.plain)

                            NavigationLink {
                                ReviewMissedQuestionsView()
                            } label: {
                                HStack {
                                    Image(systemName: "book.fill")
                                    Text("Review Missed Questions")
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                }
                                .font(RoadRulesType.bodyMedium)
                                .foregroundStyle(Color.white)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 13)
                                .frame(maxWidth: .infinity)
                                .roadRulesGlassAction(cornerRadius: 16)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 24)
                .frame(maxWidth: 680)
                .frame(maxWidth: .infinity)
            }
            .roadRulesInteractiveScroll()
        }
        .navigationTitle("Results")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            guard !recordedResult else { return }
            recordedResult = true
            testsTaken += 1
            totalScore += percentage
            lastScore = percentage
            if percentage > bestScore {
                bestScore = percentage
            }
        }
    }

    private func summaryColumn(label: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(Color.white)
            Text(label)
                .font(RoadRulesType.caption)
                .foregroundStyle(Color.white.opacity(0.76))
        }
        .frame(maxWidth: .infinity)
    }
}
