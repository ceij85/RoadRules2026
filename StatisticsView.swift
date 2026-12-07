import SwiftUI

struct StatisticsView: View {
    @Environment(\.roadRulesBackdrop) private var backdrop

    @AppStorage("bestScore") private var bestScore = 0
    @AppStorage("lastScore") private var lastScore = 0
    @AppStorage("testsTaken") private var testsTaken = 0
    @AppStorage("totalScore") private var totalScore = 0
    @AppStorage("cardsViewed") private var cardsViewed = 0
    @State private var showResetConfirm = false

    private var averageScore: Int {
        testsTaken == 0 ? 0 : totalScore / testsTaken
    }

    private var missedCount: Int {
        MissedQuestionStore.loadEntries().count
    }

    var body: some View {
        ZStack {
            RoadRulesBackdrop(style: backdrop)

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    RoadRulesGlassCard(padding: 18) {
                        VStack(alignment: .leading, spacing: 14) {
                            RoadRulesEyebrow(text: "Performance Summary")

                            HStack(spacing: 12) {
                                metricBox(title: "Best Score", value: "\(bestScore)%", tint: RoadRulesPalette.verified)
                                metricBox(title: "Last Score", value: "\(lastScore)%", tint: backdrop.accent)
                            }
                            HStack(spacing: 12) {
                                metricBox(title: "Average", value: "\(averageScore)%", tint: backdrop.accent)
                                metricBox(title: "Tests Taken", value: "\(testsTaken)", tint: RoadRulesPalette.inkPrimary)
                            }
                        }
                    }

                    RoadRulesGlassCard(padding: 18) {
                        VStack(alignment: .leading, spacing: 12) {
                            RoadRulesEyebrow(text: "Milestones")

                            achievementRow(title: "First Practice Test", unlocked: testsTaken >= 1, icon: "flag.checkered")
                            achievementRow(title: "Consistent Prep (5 Tests)", unlocked: testsTaken >= 5, icon: "flame.fill")
                            achievementRow(title: "Permit Ready (80%+)", unlocked: bestScore >= 80, icon: "checkmark.shield.fill")
                            achievementRow(title: "Honor Roll (90%+)", unlocked: bestScore >= 90, icon: "star.fill")
                            achievementRow(title: "Perfect Score (100%)", unlocked: bestScore == 100, icon: "crown.fill")
                            achievementRow(title: "Flashcard Explorer (15 Cards)", unlocked: cardsViewed >= 15, icon: "rectangle.stack.fill")
                        }
                    }

                    RoadRulesGlassContainer {
                        NavigationLink {
                            ReviewMissedQuestionsView()
                        } label: {
                            HStack {
                                Image(systemName: "book.fill")
                                    .foregroundStyle(missedCount > 0 ? RoadRulesPalette.caution : RoadRulesPalette.verified)
                                Text(missedCount == 0 ? "Review Missed Questions" : "Review \(missedCount) Missed \(missedCount == 1 ? "Rule" : "Rules")")
                                Spacer()
                                Image(systemName: "chevron.right")
                            }
                            .font(RoadRulesType.bodyMedium.weight(.semibold))
                            .foregroundStyle(RoadRulesPalette.inkPrimary)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 14)
                            .frame(maxWidth: .infinity)
                            .roadRulesGlassAction(
                                prominent: false,
                                tint: missedCount > 0 ? RoadRulesPalette.caution : backdrop.accent,
                                cornerRadius: 18
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    RoadRulesGlassCard(padding: 16) {
                        VStack(alignment: .leading, spacing: 10) {
                            RoadRulesEyebrow(text: "Classroom & Privacy")
                            Text("Runs 100% offline with zero student accounts, zero ads, and zero personal data collected. Independent study prep aligned with the Illinois Rules of the Road (not an official Secretary of State or CPS exam).")
                                .font(RoadRulesType.caption)
                                .foregroundStyle(RoadRulesPalette.inkSecondary)
                                .lineSpacing(3)

                            Button {
                                showResetConfirm = true
                            } label: {
                                Label("Clear Device Progress", systemImage: "arrow.counterclockwise")
                                    .font(RoadRulesType.caption.weight(.semibold))
                                    .foregroundStyle(RoadRulesPalette.caution)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 7)
                                    .roadRulesGlassAction(tint: RoadRulesPalette.caution)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
            .roadRulesInteractiveScroll()
        }
        .navigationTitle("Progress & Mistakes")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(
            "Reset all scores and missed questions on this device?",
            isPresented: $showResetConfirm,
            titleVisibility: .visible
        ) {
            Button("Clear Device Progress", role: .destructive) {
                bestScore = 0
                lastScore = 0
                testsTaken = 0
                totalScore = 0
                cardsViewed = 0
                MissedQuestionStore.clearAll()
                UserDefaults.standard.removeObject(forKey: "illinois_recent_concepts_v1")
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    private func metricBox(title: String, value: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(RoadRulesType.caption)
                .foregroundStyle(RoadRulesPalette.inkSecondary)
            Text(value)
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(tint)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(RoadRulesPalette.glassWellFill)
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(RoadRulesPalette.glassWellBorder, lineWidth: 0.7)
                )
        )
    }

    private func achievementRow(title: String, unlocked: Bool, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: unlocked ? icon : "circle")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(unlocked ? RoadRulesPalette.verified : RoadRulesPalette.inkMuted)
                .frame(width: 24)
            Text(title)
                .font(RoadRulesType.subhead)
                .foregroundStyle(unlocked ? RoadRulesPalette.inkPrimary : RoadRulesPalette.inkMuted)
            Spacer()
            if unlocked {
                RoadRulesGlassPill(text: "Unlocked", tint: RoadRulesPalette.verified)
            }
        }
    }
}
