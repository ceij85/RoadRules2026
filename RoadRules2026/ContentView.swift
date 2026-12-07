import SwiftUI

struct ContentView: View {
    @Environment(\.roadRulesBackdrop) private var backdrop
    @AppStorage("roadRulesBackdrop") private var backdropRaw: String = RoadRulesBackdropStyle.cobaltHorizon.rawValue
    @AppStorage("bestScore") private var bestScore = 0
    @AppStorage("testsTaken") private var testsTaken = 0
    @AppStorage("totalScore") private var totalScore = 0
    @AppStorage("missedQuestions") private var missedQuestionsData = ""

    @State private var selectedCategory: QuestionCategory = .all
    @State private var questionCount: Int = 35
    @State private var showThemePicker = false

    private var activeBackdrop: RoadRulesBackdropStyle {
        RoadRulesBackdropStyle(rawValue: backdropRaw) ?? .cobaltHorizon
    }

    private var averageScore: Int {
        testsTaken == 0 ? 0 : totalScore / testsTaken
    }

    private var missedCount: Int {
        missedQuestionsData
            .split(separator: "\n")
            .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            .count
    }

    var body: some View {
        NavigationStack {
            ZStack {
                RoadRulesBackdrop(style: activeBackdrop)

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        headerSection
                        readinessCard
                        practiceLaunchCard
                        studyGrid
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 18)
                    .frame(maxWidth: 740)
                    .frame(maxWidth: .infinity)
                }
                .roadRulesInteractiveScroll()
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showThemePicker = true
                    } label: {
                        Label("Theme", systemImage: "sparkles")
                            .font(RoadRulesType.caption.weight(.semibold))
                    }
                }
            }
            .sheet(isPresented: $showThemePicker) {
                themePickerSheet
                    .environment(\.roadRulesBackdrop, activeBackdrop)
                    .tint(activeBackdrop.accent)
                    .preferredColorScheme(activeBackdrop.prefersLightAppearance ? .light : .dark)
                    .presentationDetents([.medium, .large])
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack(spacing: 14) {
            RoadRulesEmblem(size: 54)
            VStack(alignment: .leading, spacing: 3) {
                RoadRulesEyebrow(text: "Illinois Rules of the Road")
                Text("Road Rules 2026")
                    .font(RoadRulesType.displayTitle)
                    .foregroundStyle(RoadRulesPalette.inkPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Text("Fresh permit questions generated every session")
                    .font(RoadRulesType.caption)
                    .foregroundStyle(RoadRulesPalette.inkSecondary)
            }
            Spacer()
        }
        .padding(.top, 4)
    }

    // MARK: - Stats Overview Card

    private var readinessCard: some View {
        RoadRulesGlassCard(padding: 16) {
            HStack(spacing: 0) {
                statColumn(title: "Best Score", value: "\(bestScore)%", tint: RoadRulesPalette.verified)
                dividerLine
                statColumn(title: "Average", value: "\(averageScore)%", tint: backdrop.accent)
                dividerLine
                statColumn(title: "Tests", value: "\(testsTaken)", tint: RoadRulesPalette.inkPrimary)
                dividerLine
                statColumn(
                    title: "To Review",
                    value: "\(missedCount)",
                    tint: missedCount > 0 ? RoadRulesPalette.caution : RoadRulesPalette.verified
                )
            }
        }
    }

    private func statColumn(title: String, value: String, tint: Color) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(tint)
            Text(title)
                .font(RoadRulesType.caption)
                .foregroundStyle(RoadRulesPalette.inkSecondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
    }

    private var dividerLine: some View {
        Rectangle()
            .fill(RoadRulesPalette.glassWellBorder)
            .frame(width: 1, height: 34)
    }

    // MARK: - Dynamic Practice Test Hero Card

    private var practiceLaunchCard: some View {
        RoadRulesGlassCard(accentBorder: backdrop.accent.opacity(0.45), padding: 18) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        RoadRulesEyebrow(text: "Dynamic Permit Test")
                        Text("Practice Exam")
                            .font(RoadRulesType.sectionTitle)
                            .foregroundStyle(RoadRulesPalette.inkPrimary)
                    }
                    Spacer()
                    RoadRulesGlassPill(text: "Fresh Set", tint: backdrop.accent)
                }

                Text("Each run builds a new test with varied scenarios, shuffled options, and missed-rule priority so you learn the rules instead of memorizing answers.")
                    .font(RoadRulesType.subhead)
                    .foregroundStyle(RoadRulesPalette.inkSecondary)
                    .lineSpacing(3)

                VStack(alignment: .leading, spacing: 10) {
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

                    HStack(spacing: 10) {
                        Picker("Length", selection: $questionCount) {
                            Text("15 Quick").tag(15)
                            Text("25 Study").tag(25)
                            Text("35 Official").tag(35)
                        }
                        .pickerStyle(.segmented)
                    }
                }

                RoadRulesGlassContainer {
                    NavigationLink {
                        PracticeTestView(category: selectedCategory, questionCount: questionCount)
                    } label: {
                        HStack {
                            Image(systemName: "play.fill")
                            Text("Start Fresh Practice Test")
                            Spacer()
                            Image(systemName: "arrow.right")
                        }
                        .font(RoadRulesType.bodyMedium.weight(.semibold))
                        .foregroundStyle(Color.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 13)
                        .frame(maxWidth: .infinity)
                        .roadRulesGlassAction(prominent: true, tint: backdrop.accent, cornerRadius: 16)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - 2x2 Navigation Grid

    private var studyGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
            NavigationLink {
                StudyModeView()
            } label: {
                homeTile(
                    title: "Flashcards",
                    subtitle: "Active rule recall",
                    icon: "rectangle.on.rectangle.angled",
                    tint: backdrop.accent
                )
            }
            .buttonStyle(.plain)

            NavigationLink {
                RoadSignsView()
            } label: {
                homeTile(
                    title: "Road Signs",
                    subtitle: "Shapes & signals",
                    icon: "octagon.fill",
                    tint: RoadRulesPalette.caution
                )
            }
            .buttonStyle(.plain)

            NavigationLink {
                StatisticsView()
            } label: {
                homeTile(
                    title: "Progress & Mistakes",
                    subtitle: missedCount == 0 ? "All caught up" : "\(missedCount) to review",
                    icon: "chart.bar.xaxis",
                    tint: RoadRulesPalette.verified
                )
            }
            .buttonStyle(.plain)

            NavigationLink {
                StudyGuideView()
            } label: {
                homeTile(
                    title: "Study Guide",
                    subtitle: "Quick Illinois rules",
                    icon: "book.pages",
                    tint: backdrop.accent
                )
            }
            .buttonStyle(.plain)
        }
    }

    private func homeTile(title: String, subtitle: String, icon: String, tint: Color) -> some View {
        RoadRulesGlassCard(padding: 16, cornerRadius: 20, interactive: true) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: icon)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(tint)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(tint.opacity(0.16)))
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(RoadRulesPalette.inkMuted)
                }
                Text(title)
                    .font(RoadRulesType.cardHeading)
                    .foregroundStyle(RoadRulesPalette.inkPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Text(subtitle)
                    .font(RoadRulesType.caption)
                    .foregroundStyle(RoadRulesPalette.inkSecondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
        }
    }

    private var themePickerSheet: some View {
        NavigationStack {
            ZStack {
                RoadRulesBackdrop(style: activeBackdrop)
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Choose an optical Liquid Glass or daylight paper space.")
                            .font(RoadRulesType.caption)
                            .foregroundStyle(RoadRulesPalette.inkSecondary)

                        ForEach(RoadRulesBackdropStyle.allCases) { style in
                            let selected = style == activeBackdrop
                            Button {
                                backdropRaw = style.rawValue
                            } label: {
                                RoadRulesGlassCard(
                                    accentBorder: selected ? style.accent.opacity(0.65) : nil,
                                    padding: 14,
                                    cornerRadius: 16,
                                    interactive: true
                                ) {
                                    HStack(spacing: 14) {
                                        Circle()
                                            .fill(
                                                LinearGradient(
                                                    colors: [style.accent, style.secondaryGlow],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                            .frame(width: 28, height: 28)
                                            .overlay(
                                                Circle()
                                                    .strokeBorder(Color.white.opacity(0.45), lineWidth: 1)
                                            )

                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(style.rawValue)
                                                .font(RoadRulesType.cardHeading)
                                                .foregroundStyle(RoadRulesPalette.inkPrimary)
                                            Text(style.prefersLightAppearance ? "Light paper surface" : "Clear Liquid Glass")
                                                .font(RoadRulesType.caption)
                                                .foregroundStyle(RoadRulesPalette.inkSecondary)
                                        }

                                        Spacer()

                                        if selected {
                                            Image(systemName: "checkmark.circle.fill")
                                                .font(.title3)
                                                .foregroundStyle(style.accent)
                                        }
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Appearance")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { showThemePicker = false }
                        .foregroundStyle(activeBackdrop.accent)
                }
            }
        }
    }
}
