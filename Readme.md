# Road Rules 2026 — Illinois Permit Prep

A native SwiftUI iOS & iPadOS study companion for the **Illinois Rules of the Road** written permit exam, built under **BBMAG23** with an optical **Clear Liquid Glass** interface, an offline **Dynamic Question Generator**, and **zero accounts, zero ads, and zero student tracking**.

- **Public Beta (Apple TestFlight):** https://testflight.apple.com/join/nTcRJD7w

---

## Recent Updates (`v1.0` · Build `5` — December 2026)

- **Official Illinois Test Length (`35` Questions)**:
  - Updated default practice exams to **35 questions** (`80%` passing standard = `28/35`), with length options for `15 Quick`, `25 Study`, and `35 Official`.
- **Classroom & Shared iPad Readiness (`StatisticsView`)**:
  - Added an inline **Classroom & Privacy** notice and two-tap **Clear Device Progress** reset so shared school iPads wipe scores and missed rules cleanly between classes.
- **Appearance Picker Sheet (`ContentView`)**:
  - Replaced the toolbar dropdown menu with an interactive **Appearance** sheet displaying live color swatches across all four optical Liquid Glass & paper spaces.
- **TestFlight / Release Packaging (`v1.0` · Build `5`)**:
  - Configured bundle identifier (`com.charlesingram.RoadRules2026`), signing team, universal iPhone + iPad support (`iOS 17.0+`), `1024×1024` app icon (`Assets.xcassets`), and export-compliance declaration (`ITSAppUsesNonExemptEncryption = NO`).

---

## Capability List

| Area | Capabilities |
| :--- | :--- |
| **Dynamic Practice Tests** | Generates fresh `15`, `25`, or official `35`-question Illinois permit exams every session across **Road Rules**, **Speed Limits**, **Road Signs**, **Parking & Sharing**, and **Safety & Penalties**; parameterized rule scenarios (hill parking slope × curb matrix, two-lane vs. divided four-lane school bus laws, parking clearance distances, headlight/high-beam distances, right-of-way, sign shapes/colors, and Scott's Law); randomized distractors and choices; anti-repeat concept memory; missed-rule prioritization; immediate Illinois rule explanation upon lock-in. |
| **Flashcards (`StudyModeView`)** | Topic-filtered active-recall flashcards powered by the expanded Illinois rule generator with tap-to-flip explanations. |
| **Road Signs & Shapes (`RoadSignsView`)** | Custom vector-drawn Illinois regulatory, warning, guide, construction, railroad, and school zone signs with shape-and-color recognition cues. |
| **Searchable Study Guide (`StudyGuideView`)** | Instant offline keyword reference covering Illinois speed zones, parking clearances, right-of-way rules, headlights/wipers, and penalties. |
| **Mistake Review & Progress (`ReviewMissedQuestionsView`, `StatisticsView`)** | Persists missed rules locally for targeted drilling, tracks best/average/last scores and milestones, and provides one-tap **Clear Device Progress** for shared classroom devices—without cloud accounts or analytics SDKs. |
| **Optical Liquid Glass (`RoadRulesGlassSystem`)** | Four selectable spaces (*Cobalt Horizon*, *Midnight Route*, *Emerald Route*, *Daylight Paper*) via the **Appearance** sheet, dual-bevel specular rim highlights, and full support for Reduce Transparency and Increased Contrast. |
| **Privacy & Offline First** | Runs 100% offline with zero accounts, zero network calls, zero ads, and zero personal data collection. |

---

## Author

Charles E. Ingram Jr. · BBMAG23
