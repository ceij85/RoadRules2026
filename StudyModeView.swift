import SwiftUI

struct StudyModeView: View {
    @Environment(\.roadRulesBackdrop) private var backdrop

    @State private var deck: [StudyQuestion] = IllinoisQuestionGenerator.generateStudyFlashcards(category: .all)
    @State private var currentQuestion = 0
    @State private var showAnswer = false
    @State private var selectedCategory: QuestionCategory = .all

    @AppStorage("cardsViewed") private var cardsViewed = 0
    @AppStorage("roadRulesViewed") private var roadRulesViewed = 0
    @AppStorage("roadSignsViewed") private var roadSignsViewed = 0
    @AppStorage("safetyViewed") private var safetyViewed = 0

    private func refreshDeck() {
        deck = IllinoisQuestionGenerator.generateStudyFlashcards(category: selectedCategory)
        currentQuestion = 0
        showAnswer = false
    }

    private func advanceCard() {
        guard !deck.isEmpty else { return }
        let activeCategory = deck[min(currentQuestion, deck.count - 1)].category
        cardsViewed += 1

        switch activeCategory {
        case QuestionCategory.roadRules.rawValue, QuestionCategory.speedLimits.rawValue:
            roadRulesViewed += 1
        case QuestionCategory.roadSigns.rawValue:
            roadSignsViewed += 1
        case QuestionCategory.safetyAndPenalties.rawValue, QuestionCategory.parkingAndSharing.rawValue:
            safetyViewed += 1
        default:
            break
        }

        if currentQuestion + 1 < deck.count {
            currentQuestion += 1
            showAnswer = false
        } else {
            refreshDeck()
        }
    }

    var body: some View {
        ZStack {
            RoadRulesBackdrop(style: backdrop)

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    categoryFilterBar
                    statsStrip

                    if deck.isEmpty {
                        RoadRulesGlassCard {
                            Text("No flashcards match this topic yet.")
                                .font(RoadRulesType.body)
                                .foregroundStyle(RoadRulesPalette.inkSecondary)
                        }
                    } else {
                        let card = deck[min(currentQuestion, deck.count - 1)]

                        RoadRulesGlassCard(accentBorder: backdrop.accent.opacity(0.35), padding: 22) {
                            VStack(alignment: .leading, spacing: 16) {
                                HStack {
                                    RoadRulesGlassPill(text: card.category, tint: backdrop.accent)
                                    Spacer()
                                    Text("Card \(currentQuestion + 1) of \(deck.count)")
                                        .font(RoadRulesType.caption)
                                        .monospacedDigit()
                                        .foregroundStyle(RoadRulesPalette.inkMuted)
                                }

                                Text(card.question)
                                    .font(RoadRulesType.sectionTitle)
                                    .foregroundStyle(RoadRulesPalette.inkPrimary)
                                    .lineSpacing(4)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.vertical, 6)

                                if showAnswer {
                                    VStack(alignment: .leading, spacing: 10) {
                                        Divider().overlay(RoadRulesPalette.glassWellBorder)
                                        RoadRulesEyebrow(text: "Answer")
                                        Text(card.answer)
                                            .font(RoadRulesType.cardHeading)
                                            .foregroundStyle(RoadRulesPalette.verified)

                                        if !card.explanation.isEmpty {
                                            Text(card.explanation)
                                                .font(RoadRulesType.subhead)
                                                .foregroundStyle(RoadRulesPalette.inkSecondary)
                                                .lineSpacing(3)
                                        }
                                    }
                                    .transition(.opacity.combined(with: .move(edge: .top)))
                                }
                            }
                        }

                        RoadRulesGlassContainer(spacing: 12) {
                            HStack(spacing: 12) {
                                Button {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        showAnswer.toggle()
                                    }
                                } label: {
                                    Label(showAnswer ? "Hide Answer" : "Reveal Answer", systemImage: showAnswer ? "eye.slash" : "eye")
                                        .font(RoadRulesType.bodyMedium.weight(.semibold))
                                        .foregroundStyle(Color.white)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 13)
                                        .frame(maxWidth: .infinity)
                                        .roadRulesGlassAction(prominent: true, tint: backdrop.accent, cornerRadius: 16)
                                }
                                .buttonStyle(.plain)

                                Button {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        advanceCard()
                                    }
                                } label: {
                                    Label("Next Card", systemImage: "arrow.right")
                                        .font(RoadRulesType.bodyMedium.weight(.semibold))
                                        .foregroundStyle(RoadRulesPalette.inkPrimary)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 13)
                                        .frame(maxWidth: .infinity)
                                        .roadRulesGlassAction(cornerRadius: 16)
                                }
                                .buttonStyle(.plain)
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
        .navigationTitle("Study Flashcards")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: selectedCategory) { _, _ in
            refreshDeck()
        }
    }

    private var categoryFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(QuestionCategory.allCases) { category in
                    let isSelected = selectedCategory == category
                    Button {
                        selectedCategory = category
                    } label: {
                        Label(category.rawValue, systemImage: category.symbol)
                            .font(RoadRulesType.caption.weight(.semibold))
                            .foregroundStyle(isSelected ? Color.white : RoadRulesPalette.inkSecondary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .roadRulesGlassAction(prominent: isSelected, tint: isSelected ? backdrop.accent : nil)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var statsStrip: some View {
        RoadRulesGlassCard(padding: 12, cornerRadius: 16) {
            HStack(spacing: 12) {
                Label("\(cardsViewed) Studied", systemImage: "rectangle.stack")
                Spacer()
                Text("Rules \(roadRulesViewed) · Signs \(roadSignsViewed) · Safety \(safetyViewed)")
                    .monospacedDigit()
                    .foregroundStyle(RoadRulesPalette.inkSecondary)
            }
            .font(RoadRulesType.caption)
            .foregroundStyle(backdrop.accent)
        }
    }
}
