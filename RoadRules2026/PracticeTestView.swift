import SwiftUI

struct PracticeTestView: View {
    @Environment(\.roadRulesBackdrop) private var backdrop

    let category: QuestionCategory
    let questionCount: Int

    @State private var quizQuestions: [Question]
    @State private var currentQuestion = 0
    @State private var score = 0
    @State private var selectedAnswer: String? = nil
    @State private var quizComplete = false

    init(category: QuestionCategory = .all, questionCount: Int = 15) {
        self.category = category
        self.questionCount = questionCount
        _quizQuestions = State(
            initialValue: IllinoisQuestionGenerator.generatePracticeTest(
                count: questionCount,
                category: category
            )
        )
    }

    private func startBrandNewTest() {
        quizQuestions = IllinoisQuestionGenerator.generatePracticeTest(
            count: questionCount,
            category: category
        )
        currentQuestion = 0
        score = 0
        selectedAnswer = nil
        quizComplete = false
    }

    var body: some View {
        ZStack {
            if quizComplete {
                ResultsView(
                    score: score,
                    totalQuestions: max(1, quizQuestions.count),
                    restartQuiz: startBrandNewTest
                )
            } else {
                RoadRulesBackdrop(style: backdrop)

                if quizQuestions.isEmpty {
                    RoadRulesGlassCard {
                        VStack(spacing: 12) {
                            Text("No questions available for this filter.")
                                .font(RoadRulesType.cardHeading)
                                .foregroundStyle(RoadRulesPalette.inkPrimary)
                            Button("Generate Full Test") {
                                startBrandNewTest()
                            }
                            .font(RoadRulesType.bodyMedium)
                            .foregroundStyle(Color.white)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .roadRulesGlassAction(prominent: true, tint: backdrop.accent)
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(20)
                } else {
                    let question = quizQuestions[min(currentQuestion, quizQuestions.count - 1)]
                    ScrollView {
                        VStack(alignment: .leading, spacing: 18) {
                            progressHeader(for: question)
                            questionPromptCard(question)
                            answerChoicesList(for: question)

                            if selectedAnswer != nil {
                                explanationCard(for: question)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                        .frame(maxWidth: 720)
                        .frame(maxWidth: .infinity)
                    }
                    .roadRulesInteractiveScroll()
                }
            }
        }
        .navigationTitle(category == .all ? "Practice Exam" : category.rawValue)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !quizComplete {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        startBrandNewTest()
                    } label: {
                        Label("New Set", systemImage: "arrow.clockwise")
                            .font(RoadRulesType.caption.weight(.semibold))
                    }
                }
            }
        }
    }

    private func progressHeader(for question: Question) -> some View {
        RoadRulesGlassCard(padding: 14, cornerRadius: 18) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Question \(currentQuestion + 1) of \(quizQuestions.count)")
                        .font(RoadRulesType.subhead.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(RoadRulesPalette.inkPrimary)
                    Spacer()
                    RoadRulesGlassPill(text: "Score: \(score)", tint: RoadRulesPalette.verified)
                }

                ProgressView(value: Double(currentQuestion + (selectedAnswer != nil ? 1 : 0)), total: Double(max(1, quizQuestions.count)))
                    .tint(backdrop.accent)

                HStack {
                    Label(question.category.rawValue, systemImage: question.category.symbol)
                        .font(RoadRulesType.caption)
                        .foregroundStyle(backdrop.accent)
                    Spacer()
                }
            }
        }
    }

    private func questionPromptCard(_ question: Question) -> some View {
        RoadRulesGlassCard(padding: 20) {
            Text(question.question)
                .font(RoadRulesType.sectionTitle)
                .foregroundStyle(RoadRulesPalette.inkPrimary)
                .lineSpacing(4)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func answerChoicesList(for question: Question) -> some View {
        RoadRulesGlassContainer(spacing: 10) {
            VStack(spacing: 10) {
                ForEach(question.answers, id: \.self) { answer in
                    let hasAnswered = selectedAnswer != nil
                    let isSelected = selectedAnswer == answer
                    let isCorrect = answer == question.correctAnswer

                    let tint: Color? = {
                        guard hasAnswered else { return nil }
                        if isCorrect { return RoadRulesPalette.verified }
                        if isSelected { return RoadRulesPalette.danger }
                        return nil
                    }()

                    Button {
                        guard selectedAnswer == nil else { return }
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedAnswer = answer
                            if isCorrect {
                                score += 1
                            } else {
                                MissedQuestionStore.saveMissed(
                                    question: question.question,
                                    correctAnswer: question.correctAnswer
                                )
                            }
                        }
                    } label: {
                        HStack(spacing: 12) {
                            if hasAnswered {
                                Image(systemName: isCorrect ? "checkmark.circle.fill" : (isSelected ? "xmark.circle.fill" : "circle"))
                                    .font(.title3)
                                    .foregroundStyle(isCorrect ? RoadRulesPalette.verified : (isSelected ? RoadRulesPalette.danger : RoadRulesPalette.inkMuted))
                            } else {
                                Image(systemName: "circle")
                                    .font(.title3)
                                    .foregroundStyle(backdrop.accent.opacity(0.75))
                            }

                            Text(answer)
                                .font(RoadRulesType.bodyMedium)
                                .foregroundStyle(RoadRulesPalette.inkPrimary)
                                .multilineTextAlignment(.leading)

                            Spacer()
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .roadRulesGlassAction(
                            prominent: hasAnswered && (isCorrect || isSelected),
                            tint: tint,
                            cornerRadius: 16
                        )
                    }
                    .buttonStyle(.plain)
                    .disabled(hasAnswered)
                }
            }
        }
    }

    private func explanationCard(for question: Question) -> some View {
        let wasCorrect = selectedAnswer == question.correctAnswer
        let accent = wasCorrect ? RoadRulesPalette.verified : RoadRulesPalette.caution

        return RoadRulesGlassCard(accentBorder: accent, padding: 18) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Image(systemName: wasCorrect ? "checkmark.seal.fill" : "info.circle.fill")
                        .foregroundStyle(accent)
                    Text(wasCorrect ? "Correct" : "Rule Check")
                        .font(RoadRulesType.cardHeading)
                        .foregroundStyle(accent)
                }

                if !wasCorrect {
                    Text("Correct answer: \(question.correctAnswer)")
                        .font(RoadRulesType.subhead.weight(.semibold))
                        .foregroundStyle(RoadRulesPalette.inkPrimary)
                }

                if !question.explanation.isEmpty {
                    Text(question.explanation)
                        .font(RoadRulesType.subhead)
                        .foregroundStyle(RoadRulesPalette.inkSecondary)
                        .lineSpacing(3)
                }

                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        if currentQuestion < quizQuestions.count - 1 {
                            currentQuestion += 1
                            selectedAnswer = nil
                        } else {
                            quizComplete = true
                        }
                    }
                } label: {
                    HStack {
                        Text(currentQuestion < quizQuestions.count - 1 ? "Next Question" : "See Your Results")
                        Spacer()
                        Image(systemName: "arrow.right")
                    }
                    .font(RoadRulesType.bodyMedium.weight(.semibold))
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity)
                    .roadRulesGlassAction(prominent: true, tint: backdrop.accent, cornerRadius: 14)
                }
                .buttonStyle(.plain)
            }
        }
    }
}
