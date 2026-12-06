import Foundation

// MARK: - Dynamic Illinois Permit Question Generator
// Synthesizes fresh, non-repetitive Illinois Rules of the Road questions on every
// session using parameterized scenarios, varied question templates, contextual
// distractors, choice shuffling, and anti-repeat history tracking.

enum IllinoisQuestionGenerator {

    private static let recentConceptsKey = "illinois_recent_concepts_v1"
    private static let maxRecentHistory = 36

    // MARK: - Public Test & Study Generation

    static func generatePracticeTest(
        count: Int = 15,
        category: QuestionCategory = .all,
        prioritizeWeakConcepts: Bool = true
    ) -> [Question] {
        var pool = buildAllCandidateVariations(for: category)

        let recentIDs = Set(UserDefaults.standard.stringArray(forKey: recentConceptsKey) ?? [])
        let missedTexts = Set(MissedQuestionStore.loadEntries().map(\.question))

        // Group variations by conceptID so a single test never asks two versions of the exact same rule
        let grouped = Dictionary(grouping: pool, by: \.conceptID)
        var pickedPerConcept: [Question] = grouped.values.compactMap { variants in
            variants.randomElement()
        }

        // Partition into fresh (not recently seen / missed) vs recently seen
        pickedPerConcept.shuffle()

        var fresh = pickedPerConcept.filter { !recentIDs.contains($0.conceptID) }
        var seen = pickedPerConcept.filter { recentIDs.contains($0.conceptID) }

        if prioritizeWeakConcepts && !missedTexts.isEmpty {
            let missedFirst = fresh.filter { q in
                missedTexts.contains(where: { $0.localizedCaseInsensitiveContains(q.conceptKeyHint) || q.question == $0 })
            }
            let others = fresh.filter { q in !missedFirst.contains(where: { $0.id == q.id }) }
            fresh = missedFirst.shuffled() + others.shuffled()
        }

        seen.shuffle()
        let ordered = fresh + seen
        let chosen = Array(ordered.prefix(min(count, ordered.count)))

        // Update recent concept history
        var updatedHistory = UserDefaults.standard.stringArray(forKey: recentConceptsKey) ?? []
        updatedHistory.append(contentsOf: chosen.map(\.conceptID))
        if updatedHistory.count > maxRecentHistory {
            updatedHistory = Array(updatedHistory.suffix(maxRecentHistory))
        }
        UserDefaults.standard.set(updatedHistory, forKey: recentConceptsKey)

        // Reset pool if all concepts were exhausted
        if fresh.count < count {
            UserDefaults.standard.set(chosen.map(\.conceptID), forKey: recentConceptsKey)
        }

        pool.removeAll()
        return chosen
    }

    static func generateStudyFlashcards(category: QuestionCategory = .all) -> [StudyQuestion] {
        let generated = buildAllCandidateVariations(for: category)
        let grouped = Dictionary(grouping: generated, by: \.conceptID)
        return grouped.values.compactMap { variants in
            guard let q = variants.randomElement() else { return nil }
            return StudyQuestion(
                question: q.question,
                answer: q.correctAnswer,
                explanation: q.explanation,
                category: q.category.rawValue
            )
        }
        .shuffled()
    }

    // MARK: - Candidate Pool (Parametric Generators + Varied Templates)

    private static func buildAllCandidateVariations(for category: QuestionCategory) -> [Question] {
        var all: [Question] = []
        all.append(contentsOf: generateSpeedLimitQuestions())
        all.append(contentsOf: generateParkingDistanceQuestions())
        all.append(contentsOf: generateHillParkingQuestions())
        all.append(contentsOf: generateSchoolBusQuestions())
        all.append(contentsOf: generateHeadlightAndBeamQuestions())
        all.append(contentsOf: generateRightOfWayQuestions())
        all.append(contentsOf: generateRoadSignQuestions())
        all.append(contentsOf: generateTrafficSignalQuestions())
        all.append(contentsOf: generateSharingAndDistanceQuestions())
        all.append(contentsOf: generateSafetyAndPenaltyQuestions())

        if category == .all {
            return all
        }
        return all.filter { $0.category == category }
    }

    private static func makeQuestion(
        conceptID: String,
        category: QuestionCategory,
        question: String,
        correct: String,
        distractors: [String],
        explanation: String
    ) -> Question {
        let uniqueDistractors = Array(Set(distractors.filter { $0 != correct })).shuffled().prefix(3)
        let choices = (Array(uniqueDistractors) + [correct]).shuffled()
        return Question(
            conceptID: conceptID,
            category: category,
            question: question,
            answers: choices,
            correctAnswer: correct,
            explanation: explanation
        )
    }

    // MARK: 1. Parametric Speed Limit Scenarios

    private static func generateSpeedLimitQuestions() -> [Question] {
        struct SpeedScenario {
            let concept: String
            let stems: [String]
            let correct: String
            let pool: [String]
            let explanation: String
        }

        let scenarios: [SpeedScenario] = [
            SpeedScenario(
                concept: "speed_school_zone",
                stems: [
                    "You are driving through a marked school zone on a school day while children are present. What is the maximum speed limit?",
                    "In Illinois, what speed limit applies in a posted school zone when children are present?",
                    "When children are walking near or in an Illinois school zone on a school day, you must not exceed:"
                ],
                correct: "20 mph",
                pool: ["15 mph", "25 mph", "30 mph", "35 mph"],
                explanation: "Illinois school zones have a 20 mph speed limit on school days when children are present."
            ),
            SpeedScenario(
                concept: "speed_alley",
                stems: [
                    "Unless otherwise posted, what is the maximum legal speed limit in an alley in Illinois?",
                    "You turn into a city alley behind a row of homes. How fast are you allowed to drive?",
                    "What is the standard speed limit for driving in an Illinois alley?"
                ],
                correct: "15 mph",
                pool: ["10 mph", "20 mph", "25 mph", "30 mph"],
                explanation: "In Illinois, the statutory speed limit in any alley is 15 mph."
            ),
            SpeedScenario(
                concept: "speed_city_town",
                stems: [
                    "When no speed limit sign is posted in an Illinois city or town residential district, what is the legal maximum speed?",
                    "You are driving on a typical city or village street with no posted speed limit signs. What speed limit applies?",
                    "In an Illinois urban residential area without posted speed signs, the default speed limit is:"
                ],
                correct: "30 mph",
                pool: ["20 mph", "25 mph", "35 mph", "45 mph"],
                explanation: "The unposted default speed limit in Illinois cities, towns, and urban districts is 30 mph."
            ),
            SpeedScenario(
                concept: "speed_rural_highway",
                stems: [
                    "What is the maximum speed limit on most undivided two-lane rural highways in Illinois unless posted otherwise?",
                    "Outside city limits on a standard non-interstate Illinois highway, what is the default speed limit?",
                    "When driving on an unposted two-lane country highway in Illinois, the speed limit is:"
                ],
                correct: "55 mph",
                pool: ["45 mph", "50 mph", "65 mph", "70 mph"],
                explanation: "Illinois rural highways outside urban districts default to 55 mph unless posted higher or lower."
            ),
            SpeedScenario(
                concept: "speed_interstate",
                stems: [
                    "What is the maximum speed limit on most rural Illinois interstate highways where posted?",
                    "On rural Illinois multi-lane interstate highways outside major metro areas, passenger cars may travel up to:",
                    "Unless a lower limit is posted, the top interstate speed limit in rural Illinois is:"
                ],
                correct: "70 mph",
                pool: ["55 mph", "60 mph", "65 mph", "75 mph"],
                explanation: "Rural Illinois interstate highways have a maximum speed limit of 70 mph unless otherwise posted."
            ),
            SpeedScenario(
                concept: "speed_work_zone",
                stems: [
                    "You enter a highway construction zone with flashing amber lights and workers present. What must you do?",
                    "When approaching an Illinois road construction zone, how should you adjust your speed?",
                    "What is the rule regarding speed limits in posted Illinois highway work zones?"
                ],
                correct: "Slow down and obey the posted work-zone speed limit",
                pool: [
                    "Maintain normal highway speed unless blocked",
                    "Speed up to clear the work zone quickly",
                    "Only slow down if a flagger holds a red flag"
                ],
                explanation: "Drivers must obey posted work-zone speed limits at all times; fines increase significantly when workers are present."
            )
        ]

        return scenarios.map { item in
            makeQuestion(
                conceptID: item.concept,
                category: .speedLimits,
                question: item.stems.randomElement()!,
                correct: item.correct,
                distractors: item.pool,
                explanation: item.explanation
            )
        }
    }

    // MARK: 2. Parametric Parking Distance Scenarios

    private static func generateParkingDistanceQuestions() -> [Question] {
        struct DistanceRule {
            let concept: String
            let object: String
            let correct: String
            let pool: [String]
            let explanation: String
        }

        let rules: [DistanceRule] = [
            DistanceRule(
                concept: "park_hydrant",
                object: "a fire hydrant",
                correct: "15 feet",
                pool: ["5 feet", "10 feet", "20 feet", "30 feet"],
                explanation: "Illinois law prohibits parking within 15 feet of a fire hydrant so firefighters have immediate access."
            ),
            DistanceRule(
                concept: "park_crosswalk",
                object: "a crosswalk at an intersection",
                correct: "20 feet",
                pool: ["10 feet", "15 feet", "30 feet", "50 feet"],
                explanation: "You may not park within 20 feet of a crosswalk at an intersection to preserve sightlines for pedestrians and drivers."
            ),
            DistanceRule(
                concept: "park_fire_station",
                object: "the driveway entrance to a fire station",
                correct: "20 feet",
                pool: ["10 feet", "15 feet", "30 feet", "50 feet"],
                explanation: "Parking is prohibited within 20 feet of a fire station driveway entrance (and within 75 feet on the opposite side if posted)."
            ),
            DistanceRule(
                concept: "park_stop_signal",
                object: "a STOP sign, YIELD sign, or traffic control signal",
                correct: "30 feet",
                pool: ["15 feet", "20 feet", "40 feet", "50 feet"],
                explanation: "You must leave at least 30 feet of clearance approaching any flashing signal, stop sign, yield sign, or traffic control signal."
            ),
            DistanceRule(
                concept: "park_railroad",
                object: "the nearest rail of a railroad crossing",
                correct: "50 feet",
                pool: ["15 feet", "20 feet", "30 feet", "100 feet"],
                explanation: "Do not park within 50 feet of the nearest rail of a railroad crossing."
            )
        ]

        let templates: [(String) -> String] = [
            { obj in "In Illinois, you must park at least how many feet away from \(obj)?" },
            { obj in "Parking within how many feet of \(obj) is illegal in Illinois?" },
            { obj in "When looking for a street parking spot, how much minimum distance must you leave from \(obj)?" }
        ]

        return rules.map { rule in
            let template = templates.randomElement()!
            return makeQuestion(
                conceptID: rule.concept,
                category: .parkingAndSharing,
                question: template(rule.object),
                correct: rule.correct,
                distractors: rule.pool,
                explanation: rule.explanation
            )
        }
    }

    // MARK: 3. Parametric Hill Parking Matrix (Slope x Curb)

    private static func generateHillParkingQuestions() -> [Question] {
        let scenarios: [(concept: String, slope: String, curb: String, correct: String, explanation: String)] = [
            (
                "hill_uphill_curb",
                "uphill",
                "next to a curb",
                "Turn the front wheels away from the curb (to the left)",
                "Uphill with a curb is the one time you turn wheels away from the curb (left)—if brakes fail, the back of the front tire catches the curb."
            ),
            (
                "hill_downhill_curb",
                "downhill",
                "next to a curb",
                "Turn the front wheels toward the curb (to the right)",
                "When parked downhill with a curb, turn wheels toward the curb (right) so the car rolls into the curb instead of traffic."
            ),
            (
                "hill_no_curb",
                Bool.random() ? "uphill" : "downhill",
                "on a shoulder with no curb",
                "Turn the front wheels toward the right edge of the road",
                "Whenever there is no curb (uphill or downhill), turn your wheels toward the right shoulder so the car rolls off the roadway if brakes slip."
            )
        ]

        let distractors = [
            "Turn the front wheels away from the curb (to the left)",
            "Turn the front wheels toward the curb (to the right)",
            "Keep the front wheels pointed straight ahead",
            "Turn the front wheels toward the center of the road"
        ]

        return scenarios.map { s in
            let stems = [
                "You are parking facing \(s.slope) \(s.curb). Which way should you turn your front wheels?",
                "After shifting into Park while facing \(s.slope) \(s.curb), how should your steering wheel be turned?",
                "Which wheel position is required when parking \(s.slope) \(s.curb)?"
            ]
            return makeQuestion(
                conceptID: s.concept,
                category: .parkingAndSharing,
                question: stems.randomElement()!,
                correct: s.correct,
                distractors: distractors,
                explanation: s.explanation
            )
        }
    }

    // MARK: 4. Parametric School Bus Scenarios (Road Type x Direction)

    private static func generateSchoolBusQuestions() -> [Question] {
        let scenarios: [(concept: String, question: String, correct: String, distractors: [String], explanation: String)] = [
            (
                "bus_two_lane",
                [
                    "You are driving on a two-lane undivided street and meet a stopped school bus from the opposite direction with red lights flashing and its stop arm out. What must you do?",
                    "A school bus stops ahead on a two-lane road with flashing red lights. Traffic in which direction must stop?"
                ].randomElement()!,
                "Stop completely until the lights stop flashing and the stop arm retracts",
                [
                    "Slow to 15 mph and pass carefully",
                    "Continue driving if you are in the opposite lane",
                    "Honk once to alert students and proceed slowly"
                ],
                "On a two-lane roadway, drivers traveling in BOTH directions must stop completely for a stopped school bus with flashing red lights."
            ),
            (
                "bus_divided_four_lane",
                [
                    "You are driving on a four-lane highway divided by a median strip. A school bus on the opposite side of the median has its red lights flashing. Are you required to stop?",
                    "On a four-lane divided highway with a center barrier, a school bus stops in the oncoming lanes to pick up students. What should you do?"
                ].randomElement()!,
                "No—vehicles traveling in the opposite direction on a four-lane divided highway may proceed with caution",
                [
                    "Yes—all four lanes in both directions must always stop",
                    "Stop for 3 seconds and then accelerate",
                    "Pull onto the right shoulder and wait until the bus moves"
                ],
                "In Illinois, on a highway of four or more lanes where traffic is separated by a median/unmarked barrier, oncoming traffic in the opposite direction does not have to stop (still watch carefully for children)."
            ),
            (
                "bus_same_direction_four_lane",
                [
                    "You are following behind a school bus on a four-lane divided highway when its red lights begin flashing and its stop arm extends. What must you do?",
                    "When traveling in the same direction behind a school bus on a multi-lane road, what is required when its red lights flash?"
                ].randomElement()!,
                "Stop completely behind the bus—never pass a stopped school bus in the same direction",
                [
                    "Change to the left lane and pass at 20 mph",
                    "Proceed if no children are visible on the curb",
                    "Flash your headlights before passing"
                ],
                "Traffic traveling in the same direction behind a school bus must ALWAYS stop, regardless of how many lanes the road has."
            )
        ]

        return scenarios.map { s in
            makeQuestion(
                conceptID: s.concept,
                category: .roadRules,
                question: s.question,
                correct: s.correct,
                distractors: s.distractors,
                explanation: s.explanation
            )
        }
    }

    // MARK: 5. Headlights & High-Beam Dimming Scenarios

    private static func generateHeadlightAndBeamQuestions() -> [Question] {
        return [
            makeQuestion(
                conceptID: "beams_approaching",
                category: .safetyAndPenalties,
                question: [
                    "At night, you see an oncoming car ahead. Within how many feet must you dim your high-beam headlights?",
                    "How close to an approaching vehicle must you switch from high beams to low beams in Illinois?"
                ].randomElement()!,
                correct: "500 feet",
                distractors: ["150 feet", "300 feet", "750 feet", "1,000 feet"],
                explanation: "Illinois requires dimming your high-beam headlights within 500 feet of an approaching oncoming vehicle."
            ),
            makeQuestion(
                conceptID: "beams_following",
                category: .safetyAndPenalties,
                question: [
                    "You are driving behind another vehicle at night with your high beams on. Within how many feet must you dim them?",
                    "When following behind another car in the dark, Illinois law requires dimming high beams within:"
                ].randomElement()!,
                correct: "300 feet",
                distractors: ["100 feet", "500 feet", "700 feet", "1,000 feet"],
                explanation: "Dim high beams within 300 feet when following behind another vehicle so your lights don't blind their mirrors."
            ),
            makeQuestion(
                conceptID: "headlights_wipers",
                category: .safetyAndPenalties,
                question: [
                    "During daytime rain, you turn your windshield wipers on continuously. What does Illinois law require?",
                    "In Illinois, whenever weather forces you to use your windshield wipers continuously, you must also:"
                ].randomElement()!,
                correct: "Turn on your headlights (not just parking lights)",
                distractors: [
                    "Turn on your hazard flashers",
                    "Use only daytime running lights or parking lights",
                    "Drive with high beams on"
                ],
                explanation: "Illinois law requires headlights to be turned on from sunset to sunrise AND anytime windshield wipers are needed for rain, snow, or fog."
            )
        ]
    }

    // MARK: 6. Right-of-Way & Intersections

    private static func generateRightOfWayQuestions() -> [Question] {
        return [
            makeQuestion(
                conceptID: "row_four_way_tie",
                category: .roadRules,
                question: [
                    "You and another driver arrive at a four-way stop at the exact same moment. The other driver is to your right. Who goes first?",
                    "Two cars reach an uncontrolled or four-way intersection simultaneously. Which driver has the right-of-way?"
                ].randomElement()!,
                correct: "The driver on the right goes first",
                distractors: [
                    "The driver on the left goes first",
                    "The larger vehicle goes first",
                    "Whichever driver flashes their headlights first"
                ],
                explanation: "When two vehicles arrive at a stop or uncontrolled intersection at the same time, the driver on the left must yield to the driver on the right."
            ),
            makeQuestion(
                conceptID: "row_left_turn",
                category: .roadRules,
                question: [
                    "You have a solid green light and want to make a left turn. Oncoming cars are approaching straight through the intersection. Who has the right-of-way?",
                    "Before turning left at an intersection on a standard green circle light, you must:"
                ].randomElement()!,
                correct: "Yield to oncoming traffic and pedestrians in the crosswalk",
                distractors: [
                    "Turn immediately if you entered the intersection first",
                    "Honk so oncoming traffic yields to your turn signal",
                    "Accelerate quickly ahead of the first oncoming car"
                ],
                explanation: "A driver turning left on a solid green light must yield to oncoming vehicles going straight and to pedestrians."
            ),
            makeQuestion(
                conceptID: "row_roundabout",
                category: .roadRules,
                question: [
                    "As you approach a roundabout, cars are already circulating inside the circle. What must you do?",
                    "When entering a traffic roundabout in Illinois, who has the right-of-way?"
                ].randomElement()!,
                correct: "Yield to traffic already inside the roundabout and enter to the right",
                distractors: [
                    "Merge quickly because entering traffic has the right-of-way",
                    "Enter to the left if turning left",
                    "Come to a complete stop even when the circle is empty"
                ],
                explanation: "Always yield to traffic already circulating inside a roundabout, and always travel counterclockwise (to the right)."
            ),
            makeQuestion(
                conceptID: "row_pedestrian_crosswalk",
                category: .roadRules,
                question: [
                    "A pedestrian steps into a marked or unmarked crosswalk at an intersection while you are preparing to turn. What is the Illinois rule?",
                    "If another vehicle stops ahead of you at a crosswalk to let a pedestrian cross, what must you do?"
                ].randomElement()!,
                correct: "Stop and yield the right-of-way; never pass a vehicle stopped for a pedestrian",
                distractors: [
                    "Slow down and steer around the pedestrian",
                    "Only yield if the crosswalk has painted white stripes",
                    "Pass the stopped car if the adjacent lane is clear"
                ],
                explanation: "Drivers must stop and yield to pedestrians in any crosswalk (marked or unmarked), and must never overtake a car stopped at a crosswalk."
            ),
            makeQuestion(
                conceptID: "row_dark_signal",
                category: .roadRules,
                question: [
                    "You reach a major intersection where the traffic signals are completely dark due to a power outage. How must you treat the intersection?",
                    "If traffic lights at an intersection are out of order and not lit, what rule applies?"
                ].randomElement()!,
                correct: "Treat it as an all-way (four-way) stop",
                distractors: [
                    "Proceed without stopping if you are on the wider street",
                    "Treat it as a flashing yellow caution signal",
                    "Wait until a police officer arrives before moving"
                ],
                explanation: "Under Illinois law, an intersection with non-functioning traffic signals must be treated as an all-way stop."
            ),
            makeQuestion(
                conceptID: "row_emergency_vehicle",
                category: .roadRules,
                question: [
                    "An ambulance approaches from behind with flashing lights and a siren. What should you do?",
                    "When an emergency vehicle using lights and sirens approaches on your roadway, Illinois law requires you to:"
                ].randomElement()!,
                correct: "Pull over as close as possible to the right edge of the road and stop",
                distractors: [
                    "Stop immediately in the middle of your current lane",
                    "Speed up to stay ahead until the next intersection",
                    "Pull over to the left median on a two-way street"
                ],
                explanation: "Yield by pulling as far to the right edge of the roadway as safely possible, clear of intersections, and stopping until the emergency vehicle passes."
            )
        ]
    }

    // MARK: 7. Parametric Road Signs Matrix

    private static func generateRoadSignQuestions() -> [Question] {
        return [
            makeQuestion(
                conceptID: "sign_stop",
                category: .roadSigns,
                question: [
                    "What unique eight-sided shape is reserved exclusively for STOP signs?",
                    "If a snow-covered traffic sign is shaped like an octagon, what sign is it?"
                ].randomElement()!,
                correct: "Octagon",
                distractors: ["Triangle", "Diamond", "Pentagon", "Circle"],
                explanation: "Only a STOP sign uses an octagon (8-sided) shape so drivers recognize it even when covered in snow or seen from behind."
            ),
            makeQuestion(
                conceptID: "sign_yield",
                category: .roadSigns,
                question: [
                    "Which sign uses an inverted (downward-pointing) triangle shape?",
                    "What shape identifies a YIELD sign even from a distance?"
                ].randomElement()!,
                correct: "Downward-pointing triangle",
                distractors: ["Diamond", "Octagon", "Pentagon", "Vertical rectangle"],
                explanation: "A downward-pointing triangle always indicates a YIELD sign."
            ),
            makeQuestion(
                conceptID: "sign_school",
                category: .roadSigns,
                question: [
                    "What five-sided (pentagon) shape warns drivers of a school zone or school crossing?",
                    "A fluorescent yellow-green pentagon sign shaped like a house indicates:"
                ].randomElement()!,
                correct: "School zone or school crossing ahead",
                distractors: [
                    "Railroad crossing ahead",
                    "No-passing zone ahead",
                    "Hospital services ahead"
                ],
                explanation: "Five-sided pentagon signs warn drivers of school zones and school crossings."
            ),
            makeQuestion(
                conceptID: "sign_no_passing",
                category: .roadSigns,
                question: [
                    "A yellow pennant (long sideways triangle) mounted on the left side of a two-lane road indicates:",
                    "Which sign shape is posted on the left side of the road to mark the start of a no-passing zone?"
                ].randomElement()!,
                correct: "No-passing zone ahead",
                distractors: [
                    "Steep hill ahead",
                    "Yield to oncoming bicycles",
                    "Rest area in 1 mile"
                ],
                explanation: "A yellow pennant pointing right on the left side of a two-lane road marks the beginning of a no-passing zone."
            ),
            makeQuestion(
                conceptID: "sign_railroad",
                category: .roadSigns,
                question: [
                    "What shape is an advance railroad crossing warning sign?",
                    "A round yellow sign with a black 'X' and two 'R's warns you of:"
                ].randomElement()!,
                correct: "Round (circle) — railroad crossing ahead",
                distractors: [
                    "Diamond — construction zone ahead",
                    "Octagon — full stop required",
                    "Pentagon — school crossing ahead"
                ],
                explanation: "Round (circular) signs warn that you are approaching a railroad crossing."
            ),
            makeQuestion(
                conceptID: "sign_colors_work_zone",
                category: .roadSigns,
                question: [
                    "What color are highway construction and maintenance warning signs?",
                    "Diamond-shaped signs with an orange background alert drivers to:"
                ].randomElement()!,
                correct: "Orange — construction or maintenance work zone",
                distractors: [
                    "Yellow — general permanent hazard",
                    "Blue — motorist services",
                    "Green — route direction and distance"
                ],
                explanation: "Orange signs warn of temporary construction, road work, and maintenance hazards ahead."
            ),
            makeQuestion(
                conceptID: "sign_warning_color",
                category: .roadSigns,
                question: [
                    "What color and shape are standard permanent road warning signs (curves, merges, slippery roads)?",
                    "A yellow diamond-shaped sign tells a driver that:"
                ].randomElement()!,
                correct: "Yellow diamond — hazard or changing road condition ahead",
                distractors: [
                    "Red octagon — mandatory stop",
                    "Green rectangle — highway exit info",
                    "Blue square — rest stop or hospital"
                ],
                explanation: "Standard permanent warning signs are yellow diamonds alerting you to hazards or changing conditions ahead."
            ),
            makeQuestion(
                conceptID: "sign_regulatory",
                category: .roadSigns,
                question: [
                    "Vertical white rectangular signs with black lettering (like Speed Limit or Do Not Enter) are classified as:",
                    "Which sign color and shape tells drivers what they legally must or must not do?"
                ].randomElement()!,
                correct: "White vertical rectangle — regulatory sign (traffic law)",
                distractors: [
                    "Yellow diamond — caution only",
                    "Brown rectangle — recreation area",
                    "Blue rectangle — food and fuel"
                ],
                explanation: "White vertical rectangles are regulatory signs stating traffic laws such as speed limits, turn rules, and lane restrictions."
            )
        ]
    }

    // MARK: 8. Traffic Signals

    private static func generateTrafficSignalQuestions() -> [Question] {
        return [
            makeQuestion(
                conceptID: "signal_flashing_red",
                category: .roadSigns,
                question: [
                    "You approach an intersection with a flashing red traffic light. What must you do?",
                    "How should a driver treat a flashing red signal?"
                ].randomElement()!,
                correct: "Come to a complete stop, yield, and go only when safe (same as a STOP sign)",
                distractors: [
                    "Slow down and roll through if nobody is coming",
                    "Yield only to traffic on the right",
                    "Wait until the light turns solid green"
                ],
                explanation: "A flashing red traffic signal means the exact same thing as a STOP sign: stop completely and yield before proceeding."
            ),
            makeQuestion(
                conceptID: "signal_flashing_yellow",
                category: .roadSigns,
                question: [
                    "What does a flashing yellow traffic signal mean?",
                    "When approaching an intersection displaying a flashing yellow light, you should:"
                ].randomElement()!,
                correct: "Slow down and proceed through the intersection with caution",
                distractors: [
                    "Come to a complete stop before entering",
                    "Speed up before the light turns red",
                    "Make a U-turn at the intersection"
                ],
                explanation: "A flashing yellow light warns drivers to slow down and check carefully for cross traffic and pedestrians before proceeding."
            ),
            makeQuestion(
                conceptID: "signal_yellow_arrow",
                category: .roadSigns,
                question: [
                    "A steady yellow arrow appears in your left-turn lane. What does it indicate?",
                    "What does a solid yellow turn arrow warn you about?"
                ].randomElement()!,
                correct: "The protected turn signal is ending and is about to turn red",
                distractors: [
                    "You have unlimited protected time to turn left",
                    "Oncoming traffic now has a red light permanently",
                    "Proceed only if making a U-turn"
                ],
                explanation: "A steady yellow arrow warns that protected turning time is ending and the signal is about to turn red."
            ),
            makeQuestion(
                conceptID: "signal_right_on_red",
                category: .roadRules,
                question: [
                    "When is a right turn on a steady red light permitted in Illinois?",
                    "Before making a legal right turn on a red light in Illinois, what must you do first?"
                ].randomElement()!,
                correct: "Come to a complete stop, confirm no 'No Turn on Red' sign is posted, and yield to pedestrians and traffic",
                distractors: [
                    "Roll slowly around the corner if no cars are visible",
                    "Turn immediately after checking your right mirror only",
                    "Right turns on red are always illegal in Illinois"
                ],
                explanation: "Unless a 'No Turn on Red' sign is posted, you may turn right on red ONLY after coming to a complete stop and yielding to pedestrians and cross traffic."
            )
        ]
    }

    // MARK: 9. Sharing the Road, Passing & Following Distance

    private static func generateSharingAndDistanceQuestions() -> [Question] {
        return [
            makeQuestion(
                conceptID: "share_bike_clearance",
                category: .parkingAndSharing,
                question: [
                    "When passing a person riding a bicycle on an Illinois road, what minimum clearance must your vehicle leave?",
                    "Illinois's safe passing law requires motorists overtaking a bicyclist to leave at least:"
                ].randomElement()!,
                correct: "At least 3 feet of space between your vehicle and the bicycle",
                distractors: [
                    "At least 1 foot of space",
                    "At least 6 inches from the side mirror",
                    "Bicyclists must always pull off the road before you pass"
                ],
                explanation: "Illinois law requires drivers to leave at least 3 feet of clearance when passing a bicyclist."
            ),
            makeQuestion(
                conceptID: "share_following_distance",
                category: .parkingAndSharing,
                question: [
                    "Under normal dry daylight driving conditions, what is the minimum safe following distance behind the car ahead?",
                    "In good weather, Illinois recommends using which rule to keep a safe space cushion behind the vehicle in front of you?"
                ].randomElement()!,
                correct: "At least a 3-second following distance",
                distractors: [
                    "A 1-second following distance",
                    "One car length at highway speed",
                    "Half a second in city traffic"
                ],
                explanation: "Use at least a 3-second rule in normal conditions—and increase to 4 or more seconds in rain, snow, fog, or behind motorcycles and large trucks."
            ),
            makeQuestion(
                conceptID: "share_truck_no_zone",
                category: .parkingAndSharing,
                question: [
                    "When sharing the highway with a large semi-truck, how can you tell if you are likely outside the driver's blind spot?",
                    "What is a good rule of thumb when following behind a large commercial truck?"
                ].randomElement()!,
                correct: "If you cannot see the truck driver's face in their side mirror, they cannot see you",
                distractors: [
                    "Truck drivers have no blind spots directly behind the trailer",
                    "Stay close behind the trailer so wind resistance helps",
                    "Pass quickly on the right shoulder whenever traffic slows"
                ],
                explanation: "Large trucks have huge blind spots ('No-Zones') on all four sides. If you can't see the driver in their side mirror, they can't see you."
            ),
            makeQuestion(
                conceptID: "lane_solid_yellow",
                category: .roadRules,
                question: [
                    "You are driving on a two-lane road with a solid yellow line on your side of the center line and a broken yellow line on the opposite side. May you pass?",
                    "What does a double center line consisting of a solid yellow line on your side and a dashed yellow line on the other side mean?"
                ].randomElement()!,
                correct: "Passing is prohibited from your lane",
                distractors: [
                    "You may pass during daylight hours only",
                    "You may pass if the car ahead is going under 45 mph",
                    "Passing is allowed for both directions"
                ],
                explanation: "Never cross a solid yellow line on your side of the centerline to pass."
            )
        ]
    }

    // MARK: 10. Safety, Emergencies & Illinois Laws/Penalties

    private static func generateSafetyAndPenaltyQuestions() -> [Question] {
        return [
            makeQuestion(
                conceptID: "law_scotts_law",
                category: .safetyAndPenalties,
                question: [
                    "Under Illinois's Move Over Law (Scott's Law), what must you do when approaching a stationary emergency or maintenance vehicle with flashing lights on the roadside?",
                    "You see a police cruiser or tow truck stopped on the shoulder ahead with emergency lights flashing. What does Illinois's Scott's Law require?"
                ].randomElement()!,
                correct: "Slow down, proceed with caution, and change lanes away from the vehicle if safe",
                distractors: [
                    "Keep your speed steady so traffic behind doesn't brake",
                    "Sound your horn and stay in the lane closest to the shoulder",
                    "Stop completely on the interstate even in the far-left lane"
                ],
                explanation: "Scott's Law requires drivers approaching any stationary authorized vehicle with flashing lights to yield the right-of-way by changing lanes if safe and slowing down."
            ),
            makeQuestion(
                conceptID: "law_bac_adult",
                category: .safetyAndPenalties,
                question: [
                    "In Illinois, at what Blood Alcohol Concentration (BAC) is a driver aged 21 or older considered legally driving under the influence (DUI)?",
                    "What is the legal BAC limit for Illinois drivers 21 and older?"
                ].randomElement()!,
                correct: "0.08% or higher",
                distractors: ["0.02% or higher", "0.05% or higher", "0.10% or higher"],
                explanation: "For drivers 21 and older, 0.08% BAC (or impairment at any level) constitutes DUI in Illinois."
            ),
            makeQuestion(
                conceptID: "law_zero_tolerance",
                category: .safetyAndPenalties,
                question: [
                    "Under Illinois's Zero Tolerance law, what amount of alcohol in the system of a driver under age 21 can result in a license suspension?",
                    "For drivers under 21 in Illinois, what is the Zero Tolerance alcohol threshold?"
                ].randomElement()!,
                correct: "Any trace of alcohol (greater than 0.00%)",
                distractors: ["0.04%", "0.05%", "0.08%"],
                explanation: "Drivers under age 21 face Zero Tolerance license suspension for any detectable trace of alcohol above 0.00%."
            ),
            makeQuestion(
                conceptID: "law_hands_free",
                category: .safetyAndPenalties,
                question: [
                    "What is Illinois's law regarding handheld cell phones while driving?",
                    "Can an Illinois driver hold a phone in their hand to read a text or browse while stopped at a red light?"
                ].randomElement()!,
                correct: "Handheld phone use is illegal—even while stopped at a red light or in traffic",
                distractors: [
                    "Allowed while stopped at red lights",
                    "Allowed for drivers over age 21 on rural highways",
                    "Allowed for quick 5-second navigation taps while holding the phone"
                ],
                explanation: "Illinois prohibits holding a wireless communication device while operating a motor vehicle, including while stopped in traffic or at traffic lights."
            ),
            makeQuestion(
                conceptID: "safety_hydroplaning",
                category: .safetyAndPenalties,
                question: [
                    "Your tires lose contact with the wet road and begin to hydroplane during heavy rain. What should you do first?",
                    "If your car starts hydroplaning on standing water, how should you respond?"
                ].randomElement()!,
                correct: "Ease your foot off the accelerator, hold the wheel steady, and do not slam the brakes",
                distractors: [
                    "Slam hard on the brakes immediately",
                    "Turn the steering wheel sharply toward the shoulder",
                    "Accelerate slightly so the tires cut through the water"
                ],
                explanation: "When hydroplaning, take your foot off the gas, steer straight, and avoid hard braking until the tires regain traction."
            ),
            makeQuestion(
                conceptID: "safety_skid",
                category: .safetyAndPenalties,
                question: [
                    "If the rear of your vehicle begins to skid to the right on an icy road, which way should you steer?",
                    "When your vehicle enters a rear-wheel skid, what is the proper steering recovery technique?"
                ].randomElement()!,
                correct: "Ease off the pedals and steer gently in the direction you want the front of the car to go (into the skid)",
                distractors: [
                    "Lock up the brakes and hold the wheel straight",
                    "Steer sharply in the opposite direction of the skid",
                    "Shift into reverse while braking"
                ],
                explanation: "Steer smoothly in the direction the rear is sliding (toward where you want the car to travel) and keep off the brake and gas."
            ),
            makeQuestion(
                conceptID: "safety_tire_blowout",
                category: .safetyAndPenalties,
                question: [
                    "A front tire suddenly blows out while you are driving at highway speed. What should you do?",
                    "In the event of a sudden tire blowout, which action helps you keep control safely?"
                ].randomElement()!,
                correct: "Grip the steering wheel firmly, take your foot off the gas, and coast to a stop off the road",
                distractors: [
                    "Brake as hard as possible right away",
                    "Pull sharply onto the shoulder immediately",
                    "Shift into Park while still moving"
                ],
                explanation: "Hold the wheel steady, ease off the accelerator without slamming the brakes, and gently steer off the roadway once slowed."
            ),
            makeQuestion(
                conceptID: "safety_railroad_gates",
                category: .roadRules,
                question: [
                    "At a railroad crossing, the red lights are flashing and the crossing gate is starting to lower, though no train is visible yet. What must you do?",
                    "How far from the nearest rail must you stop when warning lights or gates signal an approaching train?"
                ].randomElement()!,
                correct: "Stop between 15 and 50 feet from the nearest rail and wait until lights stop and gates fully rise",
                distractors: [
                    "Drive around the gate if you cannot see a train",
                    "Stop within 5 feet of the tracks",
                    "Proceed once the first train passes without checking the second track"
                ],
                explanation: "Stop between 15 and 50 feet from the nearest rail whenever warning lights flash or gates lower, and never drive around a lowered gate."
            )
        ]
    }
}

private extension Question {
    var conceptKeyHint: String {
        conceptID.replacingOccurrences(of: "_", with: " ")
    }
}

// MARK: - Missed Questions Store

struct MissedEntry: Identifiable, Hashable {
    let id = UUID()
    let question: String
    let answer: String
}

enum MissedQuestionStore {
    private static let key = "missedQuestions"

    static func loadEntries() -> [MissedEntry] {
        let raw = UserDefaults.standard.string(forKey: key) ?? ""
        return raw
            .split(separator: "\n")
            .compactMap { line in
                let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmed.isEmpty else { return nil }
                let parts = trimmed.components(separatedBy: "|")
                let q = parts.first?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                guard !q.isEmpty else { return nil }
                let a = parts.count > 1 ? parts[1].trimmingCharacters(in: .whitespacesAndNewlines) : "Unknown"
                return MissedEntry(question: q, answer: a)
            }
    }

    static func saveMissed(question: String, correctAnswer: String) {
        var entries = loadEntries()
        guard !entries.contains(where: { $0.question == question }) else { return }
        entries.insert(MissedEntry(question: question, answer: correctAnswer), at: 0)
        persist(entries)
    }

    static func remove(question: String) {
        let filtered = loadEntries().filter { $0.question != question }
        persist(filtered)
    }

    static func clearAll() {
        UserDefaults.standard.removeObject(forKey: key)
    }

    private static func persist(_ entries: [MissedEntry]) {
        let serialized = entries
            .map { "\($0.question)|\($0.answer)" }
            .joined(separator: "\n")
        UserDefaults.standard.set(serialized, forKey: key)
    }
}
