import SwiftUI

struct StudyGuideSection: Identifiable {
    let id: String
    let title: String
    let icon: String
    let facts: [(label: String, detail: String)]
}

struct StudyGuideView: View {
    @Environment(\.roadRulesBackdrop) private var backdrop
    @State private var searchText = ""

    private let sections: [StudyGuideSection] = [
        StudyGuideSection(
            id: "speeds",
            title: "Illinois Speed Limits",
            icon: "speedometer",
            facts: [
                ("Alleys", "15 mph maximum unless posted otherwise."),
                ("School Zones", "20 mph on school days when children are present."),
                ("Cities & Towns", "30 mph default unposted speed limit in urban residential districts."),
                ("Rural Highways", "55 mph on most undivided two-lane highways outside city limits."),
                ("Interstates", "70 mph on most rural Illinois interstates (55–65 mph near major metro areas).")
            ]
        ),
        StudyGuideSection(
            id: "parking",
            title: "Parking Clearances & Hills",
            icon: "parkingsign.circle",
            facts: [
                ("Fire Hydrant", "At least 15 feet away."),
                ("Crosswalk / Fire Station", "At least 20 feet from an intersection crosswalk or fire station driveway."),
                ("Stop Sign / Signal", "At least 30 feet from a stop sign, yield sign, or traffic control signal."),
                ("Railroad Crossing", "At least 50 feet from the nearest rail."),
                ("Uphill with Curb", "Turn front wheels AWAY from the curb (left)."),
                ("Downhill or No Curb", "Turn front wheels TOWARD the curb or right edge of the road.")
            ]
        ),
        StudyGuideSection(
            id: "row",
            title: "Right-of-Way & School Buses",
            icon: "arrow.triangle.turn.up.right.diamond",
            facts: [
                ("4-Way Tie", "Yield to the driver on your right when arriving at the same time."),
                ("Dark Traffic Lights", "Treat an unlit signalized intersection as an all-way stop."),
                ("Pedestrians", "Yield in both marked and unmarked crosswalks; never pass a vehicle stopped for a pedestrian."),
                ("Two-Lane School Bus", "Both directions MUST stop when red lights flash and the stop arm extends."),
                ("Four-Lane Divided Bus", "Same-direction traffic always stops; oncoming traffic across a median may proceed with caution."),
                ("Scott's Law (Move Over)", "Slow down and change lanes away from stationary emergency or maintenance vehicles with flashing lights.")
            ]
        ),
        StudyGuideSection(
            id: "lights",
            title: "Headlights, Weather & Sharing",
            icon: "headlight.high.beam",
            facts: [
                ("When Required", "From sunset to sunrise, and anytime windshield wipers are in continuous use."),
                ("High-Beam Dimming", "Dim within 500 feet of an approaching vehicle and within 300 feet when following."),
                ("Bicycle Passing", "Leave at least 3 feet of clearance when passing a bicyclist."),
                ("Following Cushion", "Use at least a 3-second rule in dry daylight; 4+ seconds in rain, snow, or behind trucks.")
            ]
        ),
        StudyGuideSection(
            id: "laws",
            title: "Safety & Illinois Penalties",
            icon: "shield.checkered",
            facts: [
                ("DUI Limit (21+)", "0.08% BAC or higher (or any impairment)."),
                ("Zero Tolerance (<21)", "Any trace of alcohol above 0.00% triggers license suspension."),
                ("Handheld Phones", "Illegal to hold or use a handheld wireless device—even at red lights."),
                ("Hydroplaning / Skids", "Ease off the gas, avoid slamming brakes, and steer gently where you want the car to go.")
            ]
        )
    ]

    private var filteredSections: [StudyGuideSection] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return sections }
        return sections.compactMap { section in
            if section.title.localizedCaseInsensitiveContains(query) {
                return section
            }
            let matchingFacts = section.facts.filter {
                $0.label.localizedCaseInsensitiveContains(query) ||
                $0.detail.localizedCaseInsensitiveContains(query)
            }
            guard !matchingFacts.isEmpty else { return nil }
            return StudyGuideSection(id: section.id, title: section.title, icon: section.icon, facts: matchingFacts)
        }
    }

    var body: some View {
        ZStack {
            RoadRulesBackdrop(style: backdrop)

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    RoadRulesGlassCard(padding: 12, cornerRadius: 16) {
                        HStack(spacing: 10) {
                            Image(systemName: "magnifyingglass")
                                .foregroundStyle(backdrop.accent)
                            TextField("Search speeds, feet, signs, or rules...", text: $searchText)
                                .font(RoadRulesType.body)
                                .foregroundStyle(RoadRulesPalette.inkPrimary)
                            if !searchText.isEmpty {
                                Button {
                                    searchText = ""
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(RoadRulesPalette.inkMuted)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    ForEach(filteredSections) { section in
                        RoadRulesGlassCard(padding: 18) {
                            VStack(alignment: .leading, spacing: 14) {
                                HStack(spacing: 10) {
                                    Image(systemName: section.icon)
                                        .font(.title3.weight(.semibold))
                                        .foregroundStyle(backdrop.accent)
                                    Text(section.title)
                                        .font(RoadRulesType.sectionTitle)
                                        .foregroundStyle(RoadRulesPalette.inkPrimary)
                                }

                                ForEach(Array(section.facts.enumerated()), id: \.offset) { idx, fact in
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(fact.label)
                                            .font(RoadRulesType.subhead.weight(.semibold))
                                            .foregroundStyle(backdrop.accent)
                                        Text(fact.detail)
                                            .font(RoadRulesType.body)
                                            .foregroundStyle(RoadRulesPalette.inkSecondary)
                                            .lineSpacing(2)
                                    }
                                    if idx < section.facts.count - 1 {
                                        Divider().overlay(RoadRulesPalette.glassWellBorder)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .roadRulesInteractiveScroll()
        }
        .navigationTitle("Study Guide")
        .navigationBarTitleDisplayMode(.inline)
    }
}
