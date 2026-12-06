import SwiftUI

struct ReviewMissedQuestionsView: View {
    @Environment(\.roadRulesBackdrop) private var backdrop
    @State private var entries: [MissedEntry] = MissedQuestionStore.loadEntries()

    var body: some View {
        ZStack {
            RoadRulesBackdrop(style: backdrop)

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if entries.isEmpty {
                        RoadRulesGlassCard(padding: 24) {
                            VStack(spacing: 12) {
                                Image(systemName: "checkmark.seal.fill")
                                    .font(.system(size: 40))
                                    .foregroundStyle(RoadRulesPalette.verified)
                                Text("No Missed Questions")
                                    .font(RoadRulesType.sectionTitle)
                                    .foregroundStyle(RoadRulesPalette.inkPrimary)
                                Text("Any questions you miss during practice tests will collect here so you can master them.")
                                    .font(RoadRulesType.subhead)
                                    .foregroundStyle(RoadRulesPalette.inkSecondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    } else {
                        Text("\(entries.count) \(entries.count == 1 ? "rule" : "rules") saved from previous tests. Tap Got It once you know it.")
                            .font(RoadRulesType.caption)
                            .foregroundStyle(RoadRulesPalette.inkSecondary)
                            .padding(.horizontal, 4)

                        ForEach(entries) { entry in
                            RoadRulesGlassCard(accentBorder: RoadRulesPalette.caution.opacity(0.35), padding: 16) {
                                VStack(alignment: .leading, spacing: 10) {
                                    Text(entry.question)
                                        .font(RoadRulesType.cardHeading)
                                        .foregroundStyle(RoadRulesPalette.inkPrimary)
                                        .lineSpacing(3)

                                    VStack(alignment: .leading, spacing: 3) {
                                        RoadRulesEyebrow(text: "Correct Answer")
                                        Text(entry.answer)
                                            .font(RoadRulesType.bodyMedium)
                                            .foregroundStyle(RoadRulesPalette.verified)
                                    }

                                    HStack {
                                        Spacer()
                                        Button {
                                            withAnimation(.easeInOut(duration: 0.2)) {
                                                MissedQuestionStore.remove(question: entry.question)
                                                entries = MissedQuestionStore.loadEntries()
                                            }
                                        } label: {
                                            Label("Got It", systemImage: "checkmark")
                                                .font(RoadRulesType.caption.weight(.semibold))
                                                .foregroundStyle(RoadRulesPalette.verified)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 6)
                                                .roadRulesGlassAction(tint: RoadRulesPalette.verified)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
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
        .navigationTitle("Review Mistakes")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            entries = MissedQuestionStore.loadEntries()
        }
        .toolbar {
            if !entries.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Clear All") {
                        withAnimation {
                            MissedQuestionStore.clearAll()
                            entries = []
                        }
                    }
                    .font(RoadRulesType.caption.weight(.semibold))
                }
            }
        }
    }
}
