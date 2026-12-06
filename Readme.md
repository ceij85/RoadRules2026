# Road Rules 2026 — Illinois Permit Prep

A native SwiftUI iOS study companion for the **Illinois Rules of the Road** permit exam, built with an optical **Clear Liquid Glass** interface and an offline **Dynamic Question Generator** so learners master the rules rather than memorizing a fixed test order.

## Key Features

- **Dynamic Practice Exam Generator (`IllinoisQuestionGenerator`)**:
  - Synthesizes fresh Illinois permit tests every run (`10`, `15`, or `25` questions) across **Road Rules**, **Speed Limits**, **Road Signs**, **Parking & Sharing**, and **Safety & Penalties**.
  - Combines parameterized rule scenarios (hill parking slope × curb matrix, two-lane vs. four-lane divided school bus laws, parking clearance distances, high-beam dimming distances, right-of-way, sign shapes/colors, and Scott's Law), varied stem templates, contextual distractors, shuffled choices, anti-repeat concept memory, and missed-rule prioritization.
  - Locks selections per question and reveals a clear Illinois rule explanation before advancing.
- **Optical Liquid Glass UI (`RoadRulesGlassSystem`)**:
  - Built on iOS 26+ Clear Liquid Glass (`GlassEffectContainer`, `.glassEffect(.clear)`, dual-bevel specular rim highlights, and optical horizon caustics) with four selectable themes (`Cobalt Horizon`, `Midnight Route`, `Emerald Route`, and `Daylight Paper`).
  - Full `accessibilityReduceTransparency` and increased-contrast support.
- **Interactive Study Tools**:
  - **Flashcards**: Topic-filtered active recall cards powered by the expanded rule generator.
  - **Road Signs & Shapes**: Vector-drawn Illinois road signs with shape/color recognition tips.
  - **Searchable Study Guide**: Quick-reference rules for speeds, parking clearances, right-of-way, headlights, and Illinois penalties.
  - **Progress & Mistake Review**: Tracks best/average/last scores, unlocked milestones, and missed rules with one-tap dismissal once mastered.

## Author

Charles E. Ingram Jr.
